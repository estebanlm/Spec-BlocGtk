"
I exercise embedded-space construction, opening, unmap and remap with a real Bloc universe and a non-native widget, so lifecycle regressions are tested without opening GTK windows.
"
Class {
	#name : 'GtkBlocSpaceAdapterLifecycleTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter',
		'adapter',
		'host',
		'view'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'running' }
GtkBlocSpaceAdapterLifecycleTest >> setUp [

	super setUp.
	host := BlGtkTestHost new.
	view := BlGtkHostViewStub new.
	presenter := SpBlocSpacePresenter new.
	presenter space host: host.
	adapter := GtkBlocSpaceAdapter new.
	(adapter class slotNamed: #model) write: presenter to: adapter
]

{ #category : 'running' }
GtkBlocSpaceAdapterLifecycleTest >> tearDown [

	host ifNotNil: [
			host closeSpaces.
			host view: nil.
			host drainFrames ].
	adapter := nil.
	presenter := nil.
	view := nil.
	host := nil.
	super tearDown
]

{ #category : 'tests' }
GtkBlocSpaceAdapterLifecycleTest >> testBuildQueuesOpeningWithoutMapOrDraw [

	adapter addModelTo: view.
	self assert: presenter space isOpening.
	self assert: presenter space hostSpace isNil.
	host drainFrames.
	self assert: presenter space isOpened.
	self assert: presenter space hostSpace frontSurface isNotNil.
	self assert: view hostSpace identicalTo: presenter space hostSpace.
	self assert: host scheduledFrameCount equals: 0
]

{ #category : 'tests' }
GtkBlocSpaceAdapterLifecycleTest >> testMapWhileOpeningDoesNotReassignHost [

	adapter addModelTo: view.
	view emitMap.
	host drainFrames.
	self assert: presenter space isOpened.
	self deny: presenter space isOpening.
	self assert: host scheduledFrameCount equals: 0
]

{ #category : 'tests' }
GtkBlocSpaceAdapterLifecycleTest >> testRemapBeforeCloseFrameReopens [

	adapter addModelTo: view.
	host drainFrames.
	view emitUnmap.
	view emitMap.
	host drainFrames.
	self assert: presenter space isOpened.
	self deny: presenter space isClosing.
	self assert: view hostSpace identicalTo: presenter space hostSpace.
	self assert: host view identicalTo: view.
	self assert: host scheduledFrameCount equals: 0
]

{ #category : 'tests' }
GtkBlocSpaceAdapterLifecycleTest >> testUnmapBeforeFirstFrameCancelsOpening [

	adapter addModelTo: view.
	view emitUnmap.
	host drainFrames.
	self deny: presenter space isOpened.
	self deny: presenter space isOpening.
	self assert: presenter space hostSpace isNil.
	self assert: host view isNil.
	self assert: host scheduledFrameCount equals: 0
]

{ #category : 'tests' }
GtkBlocSpaceAdapterLifecycleTest >> testUnmapClosesAndDetachesWidget [

	adapter addModelTo: view.
	host drainFrames.
	view emitUnmap.
	self assert: host view isNil.
	self assert: view hostSpace isNil.
	host drainFrames.
	self deny: presenter space isOpened.
	self assert: presenter space hostSpace isNil.
	self assert: host scheduledFrameCount equals: 0
]
