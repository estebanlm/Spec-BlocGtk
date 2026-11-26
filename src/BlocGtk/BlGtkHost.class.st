"
I am a per-presenter, event-driven Bloc host embedded in GTK.

I own a BlParallelUniverse for frame and lifecycle processing, but no BlHostPulseLoop or background process. I coalesce requests into one-shot GTK idle actions. The drawing area only paints completed buffers; it never drives my universe.
"
Class {
	#name : 'BlGtkHost',
	#superclass : 'BlHost',
	#instVars : [
		'view',
		'universe',
		'schedulingMutex',
		'framePending',
		'frameProcess'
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

{ #category : 'testing' }
BlGtkHost >> hasUniverse [

	^ universe isNotNil
]

{ #category : 'initialization' }
BlGtkHost >> initialize [

	super initialize.
	universe := BlParallelUniverse host: self.
	schedulingMutex := Mutex new.
	framePending := false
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

{ #category : 'private' }
BlGtkHost >> processScheduledFrame [

	self schedulingMutex critical: [ framePending := false ].
	self pulse
]

{ #category : 'pulse' }
BlGtkHost >> pulse [
	"Process one frame on the GTK idle queue, never from the drawing callback."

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
	"Coalesce work into a one-shot GTK idle action, even before a host space exists."

	(view isNil and: [ self isSettled ]) ifTrue: [ ^ self ].
	self schedulingMutex critical: [
			framePending == true ifTrue: [ ^ self ].
			framePending := true ].
	[ self scheduleFrame: [ self processScheduledFrame ] ] ifCurtailed: [ self schedulingMutex critical: [ framePending := false ] ]
]

{ #category : 'lifecycle' }
BlGtkHost >> requestStop [
	"The Gtk host has no pulse loop to stop."

	
]

{ #category : 'private' }
BlGtkHost >> scheduleFrame: aBlock [

	| runLoop |
	runLoop := GRunLoop current.
	runLoop ifNil: [ self error: 'GTK must be running to schedule an embedded Bloc frame' ].
	runLoop asyncDefer: aBlock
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
	"The Gtk host stops drawing when its widget is unmapped. There is no pulse loop to stop."

	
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
