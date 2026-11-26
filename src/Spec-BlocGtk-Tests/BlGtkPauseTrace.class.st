"
I am a temporary, bounded diagnostic fixture for the embedded GTK drag-pause investigation. I record only in-memory timing and position data, without changing the production classes.
"
Class {
	#name : 'BlGtkPauseTrace',
	#superclass : 'Object',
	#instVars : [
		'rows',
		'count',
		'dropped',
		'recording',
		'frameNumber',
		'scheduleNumber',
		'bufferFrame'
	],
	#classInstVars : [
		'current'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'accessing' }
BlGtkPauseTrace class >> current [

	^ current
]

{ #category : 'recording' }
BlGtkPauseTrace >> beginFrame [

	frameNumber := frameNumber + 1.
	self record: #frameStart detail: nil
]

{ #category : 'accessing' }
BlGtkPauseTrace >> bufferFrame [

	^ bufferFrame
]

{ #category : 'recording' }
BlGtkPauseTrace >> bufferReady [

	bufferFrame := frameNumber.
	self record: #bufferReady detail: bufferFrame
]

{ #category : 'accessing' }
BlGtkPauseTrace >> dropped [

	^ dropped
]

{ #category : 'initialization' }
BlGtkPauseTrace >> initialize [

	super initialize.
	rows := Array new: 50000.
	count := 0.
	dropped := 0.
	frameNumber := 0.
	scheduleNumber := 0.
	bufferFrame := 0.
	recording := false
]

{ #category : 'testing' }
BlGtkPauseTrace >> isRecording [

	^ recording == true
]

{ #category : 'recording' }
BlGtkPauseTrace >> nextSchedule [

	scheduleNumber := scheduleNumber + 1.
	^ scheduleNumber
]

{ #category : 'recording' }
BlGtkPauseTrace >> record: aKind detail: aDetail [

	recording == true ifFalse: [ ^ self ].
	count = rows size ifTrue: [
			dropped := dropped + 1.
			^ self ].
	count := count + 1.
	rows at: count put: {
			aKind.
			Time microsecondClockValue.
			frameNumber.
			aDetail }
]

{ #category : 'recording' }
BlGtkPauseTrace >> recordEvent: aKind event: anEvent [

	self record: aKind detail: {
			anEvent identityHash.
			anEvent class name.
			anEvent position }
]

{ #category : 'accessing' }
BlGtkPauseTrace >> recordedRows [

	^ rows copyFrom: 1 to: count
]

{ #category : 'recording' }
BlGtkPauseTrace >> start [

	count := 0.
	dropped := 0.
	rows atAllPut: nil.
	recording := true
]

{ #category : 'recording' }
BlGtkPauseTrace >> stop [

	recording := false
]
