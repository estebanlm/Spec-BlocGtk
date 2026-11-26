"
I am a temporary, bounded diagnostic fixture for the embedded GTK drag-pause investigation. I record only in-memory timing and position data, without changing the production classes.
"
Class {
	#name : 'BlGtkPauseTraceHost',
	#superclass : 'BlGtkHost',
	#instVars : [
		'trace'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'factory' }
BlGtkPauseTraceHost >> newHostSpaceFor: aSpace [

	^ BlGtkPauseTraceHostSpace new
		  host: self;
		  space: aSpace;
		  view: view;
		  renderer: self newHostRenderer;
		  yourself
]

{ #category : 'pulse' }
BlGtkPauseTraceHost >> pulse [

	trace ifNil: [ ^ super pulse ].
	trace beginFrame.
	[ super pulse ] ensure: [ trace record: #frameEnd detail: nil ]
]

{ #category : 'private' }
BlGtkPauseTraceHost >> scheduleFrame: aBlock [

	| requestId |
	trace ifNil: [ ^ super scheduleFrame: aBlock ].
	requestId := trace nextSchedule.
	trace record: #scheduled detail: requestId.
	super scheduleFrame: [
			trace record: #idleEnter detail: requestId.
			aBlock value ]
]

{ #category : 'accessing' }
BlGtkPauseTraceHost >> trace [

	^ trace
]

{ #category : 'accessing' }
BlGtkPauseTraceHost >> trace: aTrace [

	trace := aTrace
]
