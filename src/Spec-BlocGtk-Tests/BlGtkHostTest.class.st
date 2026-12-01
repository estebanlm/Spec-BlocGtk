"
I test event-driven GTK host scheduling, real offscreen Bloc rendering, early GTK ownership, and frame lifecycle without creating native GTK windows.
"
Class {
	#name : 'BlGtkHostTest',
	#superclass : 'TestCase',
	#instVars : [
		'host',
		'view'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'running' }
BlGtkHostTest >> setUp [

	super setUp.
	host := BlGtkTestHost new.
	view := BlGtkHostViewStub new.
	host view: view
]

{ #category : 'running' }
BlGtkHostTest >> tearDown [

	host ifNotNil: [
			host closeSpaces.
			host view: nil.
			host drainFrames ].
	view := nil.
	host := nil.
	super tearDown
]

{ #category : 'tests' }
BlGtkHostTest >> testCloseRunsWithoutFurtherDraw [

	| embeddedSpace |
	embeddedSpace := BlSpace new
		                 host: host;
		                 yourself.
	embeddedSpace open.
	host drainFrames.
	embeddedSpace close.
	host drainFrames.
	self deny: embeddedSpace isOpened.
	self deny: embeddedSpace isClosing.
	self assert: embeddedSpace hostSpace isNil.
	self assert: view hostSpace isNil.
	self assert: host scheduledFrameCount equals: 0
]

{ #category : 'tests' }
BlGtkHostTest >> testDeferredActionRunsWithoutDraw [

	| executed |
	executed := false.
	host defer: [ executed := true ].
	self deny: executed.
	host runNextFrame.
	self assert: executed.
	self assert: view queueDrawCount equals: 0.
	self assert: host scheduledFrameCount equals: 0
]

{ #category : 'tests' }
BlGtkHostTest >> testEventsAreDispatchedOnFrameWorker [
	| frameHost embeddedSpace element records |
	frameHost := BlGtkHost new.
	frameHost view: view.
	embeddedSpace := BlSpace new
		                 host: frameHost;
		                 yourself.
	records := OrderedCollection new.
	element := BlElement new
		           extent: 20 @ 20;
		           yourself.
	element addEventHandlerOn: BlMouseDownEvent do: [ :anEvent |
		records add: (Array
				 with: Processor activeProcess name
				 with: GRunLoop current isInCallback) ].
	embeddedSpace root addChild: element.
	[
		embeddedSpace open.
		self waitUntil: [ embeddedSpace isOpened ].
		embeddedSpace enqueueEvent: (BlMouseDownEvent primary position: 5 @ 5).
		self waitUntil: [ records isNotEmpty ].
		self assert: (records first first beginsWith: 'BlocGtk frame worker').
		self deny: (records first first = 'Main Thread (GIL) Direct Callback') ] ensure: [
			embeddedSpace close.
			self waitUntil: [ embeddedSpace hostSpace isNil ].
			frameHost view: nil.
			frameHost stop ]
]

{ #category : 'tests' }
BlGtkHostTest >> testFrameRecognizesItsExecutionProcess [

	| insideFrame |
	insideFrame := false.
	host defer: [ insideFrame := host isPulseProcessActive ].
	self deny: host isPulseProcessActive.
	host drainFrames.
	self assert: insideFrame.
	self deny: host isPulseProcessActive.
	self assert: host pulseProcess isNil
]

{ #category : 'tests' }
BlGtkHostTest >> testFrameRejectsBlockingSettle [

	host defer: [ self should: [ host settle ] raise: Error ].
	host drainFrames.
	self assert: host scheduledFrameCount equals: 0
]

{ #category : 'tests' }
BlGtkHostTest >> testFrameWorkerOpensWithoutDraw [
	| idleHost embeddedSpace |
	idleHost := BlGtkHost new.
	idleHost view: view.
	embeddedSpace := BlSpace new
		                 host: idleHost;
		                 yourself.
	[
		embeddedSpace open.
		self waitUntil: [ embeddedSpace isOpened and: [ embeddedSpace hostSpace frontSurface isNotNil ] ].
		self assert: idleHost pulseProcess isNil.
		self assert: view queueDrawCount > 0 ] ensure: [
			embeddedSpace close.
			self waitUntil: [ embeddedSpace hostSpace isNil ].
			idleHost view: nil.
			idleHost stop ]
]

{ #category : 'tests' }
BlGtkHostTest >> testPendingOpenCanCloseAfterViewDetaches [

	| embeddedSpace |
	embeddedSpace := BlSpace new
		                 host: host;
		                 yourself.
	embeddedSpace open.
	embeddedSpace close.
	host view: nil.
	host drainFrames.
	self deny: embeddedSpace isOpened.
	self deny: embeddedSpace isOpening.
	self deny: embeddedSpace isClosing.
	self assert: embeddedSpace hostSpace isNil.
	self assert: host scheduledFrameCount equals: 0
]

{ #category : 'tests' }
BlGtkHostTest >> testPreBuildLayoutDoesNotScheduleWork [

	| embeddedSpace |
	host view: nil.
	embeddedSpace := BlSpace new
		                 host: host;
		                 yourself.
	embeddedSpace root addChild: BlElement new.
	self assert: embeddedSpace isPulseRequested.
	self assert: host scheduledFrameCount equals: 0.
	self assert: host pulseProcess isNil
]

{ #category : 'tests' }
BlGtkHostTest >> testPresenterOwnsGtkHostBeforeAddingChildren [

	| presenter previousProcess |
	previousProcess := Bloc preferredHost pulseProcess.
	presenter := SpBlocSpacePresenter new.
	presenter root addChild: (BlElement new
			 extent: 40 @ 40;
			 yourself).
	self assert: (presenter space host isKindOf: BlGtkHost).
	self assert: presenter space host view isNil.
	self assert: presenter space host pulseProcess isNil.
	self assert: Bloc preferredHost pulseProcess identicalTo: previousProcess
]

{ #category : 'tests' }
BlGtkHostTest >> testQueuedOpeningRunsBeforeFirstDraw [

	| embeddedSpace |
	embeddedSpace := BlSpace new
		                 host: host;
		                 yourself.
	embeddedSpace root background: Color red.
	embeddedSpace open.
	self assert: embeddedSpace isOpening.
	self deny: embeddedSpace isOpened.
	self assert: embeddedSpace hostSpace isNil.
	host drainFrames.
	self assert: embeddedSpace isOpened.
	self deny: embeddedSpace isOpening.
	self assert: embeddedSpace hostSpace frontSurface isNotNil.
	self assert: embeddedSpace hostSpace view identicalTo: view.
	self assert: host scheduledFrameCount equals: 0.
	self assert: host pulseProcess isNil
]

{ #category : 'tests' }
BlGtkHostTest >> testRenderedBufferContainsRootBackground [

	| embeddedSpace surface data |
	embeddedSpace := BlSpace new
		                 host: host;
		                 yourself.
	embeddedSpace root background: Color red.
	embeddedSpace open.
	host drainFrames.
	surface := embeddedSpace hostSpace frontSurface.
	self assert: surface isNotNil.
	data := surface getDataPtr.
	self assert: (data unsignedByteAt: 3) > 200.
	self assert: (data unsignedByteAt: 4) equals: 255
]

{ #category : 'tests' }
BlGtkHostTest >> testRequestDuringFrameSchedulesOneFollowUp [
	host defer: [ 10 timesRepeat: [ host requestPulse ] ].
	host runNextFrame.
	self assert: host framesRun equals: 1.
	self assert: host pulsesRun equals: 2.
	self assert: host scheduledFrameCount equals: 0
]

{ #category : 'tests' }
BlGtkHostTest >> testRequestPulseCoalescesFrames [
	100 timesRepeat: [ host requestPulse ].
	self assert: host scheduledFrameCount equals: 1.
	self assert: view queueDrawCount equals: 0.
	host drainFrames.
	self assert: host framesRun equals: 1.
	self assert: host pulsesRun equals: 1.
	self assert: host scheduledFrameCount equals: 0
]

{ #category : 'tests' }
BlGtkHostTest >> testResizeSchedulesRenderingAndThenBecomesIdle [

	| embeddedSpace |
	embeddedSpace := BlSpace new
		                 host: host;
		                 yourself.
	embeddedSpace open.
	host drainFrames.
	view size: 491 @ 431.
	embeddedSpace hostSpace spaceResizedTo: 491 @ 431.
	host drainFrames.
	self assert: embeddedSpace root extent equals: 491 @ 431.
	self assert: embeddedSpace hostSpace frontSurface extent equals: 491 @ 431.
	self assert: host scheduledFrameCount equals: 0
]

{ #category : 'tests' }
BlGtkHostTest >> testStartDoesNotStartPulseLoop [

	host start.
	self deny: (host isKindOf: BlPulseLoopHost).
	self assert: host pulseProcess isNil.
	self assert: host scheduledFrameCount equals: 1
]

{ #category : 'support' }
BlGtkHostTest >> waitUntil: aBlock [

	| timeout |
	timeout := Time millisecondClockValue + 1000.
	[ aBlock value ] whileFalse: [
			Time millisecondClockValue > timeout ifTrue: [ self error: 'Timed out waiting for condition' ].
			10 milliSeconds wait ]
]
