Class {
	#name : 'GtkBlocSpaceAdapterTest',
	#superclass : 'TestCase',
	#instVars : [
		'app',
		'presenter'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'support' }
GtkBlocSpaceAdapterTest >> openPresenter [

	| built |
	built := Semaphore new.
	presenter whenBuiltDo: [ built signal ].
	presenter open.
	self deny: (built waitTimeoutMilliseconds: 5000).
	self waitUntil: [ presenter adapter isNotNil ].
	self waitUntil: [ presenter space isOpened ].
	presenter space settle
]

{ #category : 'running' }
GtkBlocSpaceAdapterTest >> setUp [

	super setUp.
	GtkEngine ensureRunning.
	app := SpApplication new.
	app useBackend: #Gtk.
	presenter := SpBlocSpacePresenter newApplication: app
]

{ #category : 'running' }
GtkBlocSpaceAdapterTest >> tearDown [

	presenter ifNotNil: [ :aPresenter |
		aPresenter window ifNotNil: [ :aWindow | aWindow close ] ].
	presenter := nil.
	app := nil.
	super tearDown
]

{ #category : 'tests' }
GtkBlocSpaceAdapterTest >> testAdapterBuildsGtkBlocDrawingArea [

	self openPresenter.
	self assert: (presenter adapter widget isKindOf: GtkBlocDrawingArea)
]

{ #category : 'tests' }
GtkBlocSpaceAdapterTest >> testHostIsRunningAfterOpen [

	self openPresenter.
	self assert: presenter space host isRunning
]

{ #category : 'tests' }
GtkBlocSpaceAdapterTest >> testRendersBlocRootBackground [

	| hostSpace view back renderer data stride offset red |
	view := GtkBlocDrawingAreaStub new.
	hostSpace := BlGtkHostSpace new.
	hostSpace view: view.
	hostSpace space: BlSpace new.
	back := hostSpace backSurfaceFor: 400 @ 300.
	renderer := GtkBlocHostRendererStub new.
	renderer drawBlock: [
			back drawDuring: [ :aCanvas |
					aCanvas setPaint: Color red.
					aCanvas drawShape: (0 @ 0 extent: 400 @ 300) ] ].
	hostSpace renderer: renderer.
	hostSpace
		lockSurfaceFor: (0 @ 0 extent: 400 @ 300)
		scaleFactor: 1
		during: [ :aCanvas | "Rendering is provided by the stub renderer" ].
	self assert: hostSpace frontSurface isNotNil.
	data := hostSpace frontSurface getDataPtr.
	stride := hostSpace frontSurface stride.
	offset := 10 * stride + (10 * 4).
	red := data unsignedByteAt: offset + 3.
	self assert: red > 200
]

{ #category : 'tests' }
GtkBlocSpaceAdapterTest >> testSpaceUsesGtkHostAndHostSpace [

	self openPresenter.
	self assert: (presenter space host isKindOf: BlGtkHost).
	self assert: (presenter space hostSpace isKindOf: BlGtkHostSpace).
	self assert: presenter space hostSpace view == presenter adapter widget
]

{ #category : 'support' }
GtkBlocSpaceAdapterTest >> waitUntil: aBlock [

	| timeout |
	timeout := Time millisecondClockValue + 5000.
	[ aBlock value ] whileFalse: [
		Time millisecondClockValue > timeout ifTrue: [ self error: 'Timed out waiting for condition' ].
		10 milliSeconds wait ]
]
