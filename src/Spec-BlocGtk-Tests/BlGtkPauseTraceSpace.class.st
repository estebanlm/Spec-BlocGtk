"
I am a temporary, bounded diagnostic fixture for the embedded GTK drag-pause investigation. I record only in-memory timing and position data, without changing the production classes.
"
Class {
	#name : 'BlGtkPauseTraceSpace',
	#superclass : 'BlSpace',
	#instVars : [
		'trace'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'accessing' }
BlGtkPauseTraceSpace >> childPosition [

	^ self root children ifEmpty: [ nil ] ifNotEmpty: [ :children | children first position ]
]

{ #category : 'events' }
BlGtkPauseTraceSpace >> dequeuedEvents [

	| events |
	events := super dequeuedEvents.
	trace ifNotNil: [ trace record: #batch detail: events size ].
	^ events
]

{ #category : 'events' }
BlGtkPauseTraceSpace >> dispatchEvent: anEvent [

	(trace isNotNil and: [ anEvent isMouse ]) ifFalse: [ ^ super dispatchEvent: anEvent ].
	trace recordEvent: #dispatchStart event: anEvent.
	[ super dispatchEvent: anEvent ] ensure: [ trace recordEvent: #dispatchEnd event: anEvent ]
]

{ #category : 'pulse' }
BlGtkPauseTraceSpace >> dispatchTimeEvent: phaseClass during: actionBlock [

	trace ifNil: [ ^ super dispatchTimeEvent: phaseClass during: actionBlock ].
	trace record: #phaseStart detail: {
			phaseClass name.
			self childPosition }.
	[ super dispatchTimeEvent: phaseClass during: actionBlock ] ensure: [
			trace record: #phaseEnd detail: {
					phaseClass name.
					self childPosition } ]
]

{ #category : 'accessing' }
BlGtkPauseTraceSpace >> trace [

	^ trace
]

{ #category : 'accessing' }
BlGtkPauseTraceSpace >> trace: aTrace [

	trace := aTrace
]
