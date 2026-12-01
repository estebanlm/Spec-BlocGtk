"
I am a per-presenter, event-driven Bloc host embedded in GTK.

I own a BlParallelUniverse for frame and lifecycle processing, but no BlHostPulseLoop or periodic process. I coalesce requests into a serial frame worker that runs the universe in the Pharo system; GTK callbacks only enqueue Bloc events and request a frame. The drawing area only paints completed buffers; it never drives my universe.
"
Class {
	#name : 'BlGtkHost',
	#superclass : 'BlHost',
	#instVars : [
		'view',
		'universe',
		'schedulingMutex',
		'frameProcess',
		'frameRequested',
		'frameScheduled',
		'frameWorker',
		'frameWorkerMutex'
	],
	#category : 'BlocGtk',
	#package : 'BlocGtk'
}

{ #category : 'testing' }
BlGtkHost class >> isSupported [

	^ false
]

{ #category : 'testing' }
BlGtkHost class >> order [

	^ Float infinity
]

{ #category : 'lifecycle' }
BlGtkHost >> closeSpace: aSpace [

	self hasUniverse ifFalse: [ ^ self ].
	self universe closeSpace: aSpace.
	self requestPulse
]

{ #category : 'lifecycle' }
BlGtkHost >> closeSpaces [

	self spaces copy do: [ :each | each close ]
]

{ #category : 'pulse' }
BlGtkHost >> defer: aValuable [

	self universe defer: aValuable.
	self requestPulse
]

{ #category : 'pulse' }
BlGtkHost >> frameWorker [
	"Answer the serial worker that runs Bloc frames, restarting it if needed."

	^ self frameWorkerMutex critical: [
			frameWorker ifNil: [ frameWorker := self newFrameWorker ].
			frameWorker isRunning ifFalse: [ frameWorker restart ].
			frameWorker ]
]

{ #category : 'private' }
BlGtkHost >> frameWorkerMutex [
	^ frameWorkerMutex ifNil: [ frameWorkerMutex := Mutex new ]
]

{ #category : 'testing' }
BlGtkHost >> hasUniverse [

	^ universe isNotNil
]

{ #category : 'initialization' }
BlGtkHost >> initialize [

	super initialize.
	universe := BlParallelUniverse host: self.
	schedulingMutex := Mutex new.
	frameRequested := false.
	frameScheduled := false
]

{ #category : 'testing' }
BlGtkHost >> isPulseProcessActive [

	^ frameProcess == Processor activeProcess
]

{ #category : 'testing' }
BlGtkHost >> isRunning [

	^ view isNotNil and: [ self spaces isNotEmpty ]
]

{ #category : 'testing' }
BlGtkHost >> isSettled [

	^ self hasUniverse not or: [ universe isSettled ]
]

{ #category : 'testing' }
BlGtkHost >> isSpaceClosing: aSpace [

	^ self hasUniverse and: [ universe isSpaceClosing: aSpace ]
]

{ #category : 'testing' }
BlGtkHost >> isSpaceOpening: aSpace [

	^ self hasUniverse and: [ universe isSpaceOpening: aSpace ]
]

{ #category : 'testing' }
BlGtkHost >> isSpaceSettled: aSpace [

	^ self hasUniverse not or: [ universe isSpaceSettled: aSpace ]
]

{ #category : 'testing' }
BlGtkHost >> isSupported [

	^ view isNotNil
]

{ #category : 'constants' }
BlGtkHost >> label [

	^ 'Gtk - Embedded'
]

{ #category : 'pulse' }
BlGtkHost >> newFrameWorker [
	^ TKTWorker new
		  name: 'BlocGtk frame worker-', self identityHash printString;
		  priority: Processor userSchedulingPriority;
		  start;
		  yourself
]

{ #category : 'private' }
BlGtkHost >> newHostRenderer [

	^ BARenderer new
]

{ #category : 'factory' }
BlGtkHost >> newHostSpaceFor: aSpace [

	^ BlGtkHostSpace new
		  host: self;
		  space: aSpace;
		  view: view;
		  renderer: self newHostRenderer;
		  yourself
]

{ #category : 'lifecycle' }
BlGtkHost >> openSpace: aSpace [

	self assert: [ self isSupported ].
	self universe openSpace: aSpace.
	self requestPulse
]

{ #category : 'pulse' }
BlGtkHost >> processNextRequestedFrame [
	"Answer true when a requested frame was executed."

	| mustPulse |
	mustPulse := self schedulingMutex critical: [
			frameRequested
				ifTrue: [
						frameRequested := false.
						true ]
				ifFalse: [
						frameScheduled := false.
						false ] ].
	mustPulse ifFalse: [ ^ false ].
	self pulse.
	^ true
]

{ #category : 'pulse' }
BlGtkHost >> processScheduledFrame [
	"Run all requested frames sequentially on the frame worker."

	[ [ self processNextRequestedFrame ] whileTrue ] ensure: [
		self schedulingMutex critical: [ frameScheduled := false ] ]
]

{ #category : 'pulse' }
BlGtkHost >> pulse [
	"Process one frame on the serial frame worker, never from the GTK thread."

	| shouldPulse |
	shouldPulse := self schedulingMutex critical: [
			               frameProcess
				               ifNil: [
						               frameProcess := Processor activeProcess.
						               true ]
				               ifNotNil: [ false ] ].
	shouldPulse ifFalse: [ ^ self requestPulse ].
	[ self universe pulse ] ensure: [ self schedulingMutex critical: [ frameProcess := nil ] ]
]

{ #category : 'pulse' }
BlGtkHost >> requestPulse [
	"Coalesce work into a single serial frame task, even before a host space exists."

	| mustSchedule |
	(view isNil and: [ self isSettled ]) ifTrue: [ ^ self ].
	mustSchedule := false.
	self schedulingMutex critical: [
			frameRequested := true.
			frameScheduled ifFalse: [
					frameScheduled := true.
					mustSchedule := true ] ].
	mustSchedule ifFalse: [ ^ self ].
	[ self scheduleFrame: [ self processScheduledFrame ] ]
		ifCurtailed: [ self schedulingMutex critical: [ frameScheduled := false ] ]
]

{ #category : 'lifecycle' }
BlGtkHost >> requestStop [
	"The Gtk host has no periodic pulse loop to stop."
]

{ #category : 'private' }
BlGtkHost >> scheduleFrame: aBlock [
	"Frames run serially in a dedicated system process, never on the GTK thread."

	self frameWorker schedule: aBlock
]

{ #category : 'private' }
BlGtkHost >> schedulingMutex [

	^ schedulingMutex ifNil: [ schedulingMutex := Mutex new ]
]

{ #category : 'accessing' }
BlGtkHost >> spaces [

	^ self hasUniverse
		  ifTrue: [ universe spaces ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'lifecycle' }
BlGtkHost >> start [

	self requestPulse
]

{ #category : 'lifecycle' }
BlGtkHost >> stop [
	"Stop the frame worker when the host is shut down."

	self stopFrameWorker.
	self schedulingMutex critical: [
			frameScheduled := false.
			frameRequested := false ]
]

{ #category : 'pulse' }
BlGtkHost >> stopFrameWorker [
	| worker |
	worker := nil.
	self frameWorkerMutex critical: [
			worker := frameWorker.
			frameWorker := nil ].
	worker ifNil: [ ^ self ].
	worker purge.
	worker stop
]

{ #category : 'accessing' }
BlGtkHost >> universe [

	^ universe ifNil: [ universe := BlParallelUniverse host: self ]
]

{ #category : 'accessing' }
BlGtkHost >> view [

	^ view
]

{ #category : 'accessing' }
BlGtkHost >> view: aGtkBlocDrawingArea [

	view := aGtkBlocDrawingArea
]

{ #category : 'pulse' }
BlGtkHost >> waitUntil: conditionValuable timeOutIf: timeoutValuable onCompletion: completionBlock onTimeout: timeoutBlock [

	self denyPulseProcess.
	^ self universe
		  waitUntil: conditionValuable
		  timeOutIf: timeoutValuable
		  onCompletion: completionBlock
		  onTimeout: timeoutBlock
]
