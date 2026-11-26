"
I am a temporary, bounded diagnostic fixture for the embedded GTK drag-pause investigation. I record only in-memory timing and position data, without changing the production classes.
"
Class {
	#name : 'BlGtkPauseTraceHostSpace',
	#superclass : 'BlGtkHostSpace',
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'events' }
BlGtkPauseTraceHostSpace >> enqueueEvent: anEvent [

	anEvent isMouse ifTrue: [ host trace recordEvent: #enqueue event: anEvent ].
	super enqueueEvent: anEvent
]

{ #category : 'event handling' }
BlGtkPauseTraceHostSpace >> handleMouseDown: anEvent [

	host trace record: #gtkDown detail: anEvent position.
	super handleMouseDown: anEvent
]

{ #category : 'event handling' }
BlGtkPauseTraceHostSpace >> handleMouseMove: anEvent [

	host trace record: #gtkMotion detail: anEvent position.
	host trace isRecording ifTrue: [
		anEvent controller ifNotNil: [ :controller | host trace record: #gtkEventTime detail: controller currentEventTime ] ].
	[ super handleMouseMove: anEvent ] ensure: [ host trace record: #bridgeEnd detail: anEvent position ]
]

{ #category : 'event handling' }
BlGtkPauseTraceHostSpace >> handleMouseUp: anEvent [

	host trace record: #gtkUp detail: anEvent position.
	super handleMouseUp: anEvent
]

{ #category : 'rendering' }
BlGtkPauseTraceHostSpace >> paintOn: aContext [

	host trace record: #paintStart detail: host trace bufferFrame.
	[ super paintOn: aContext ] ensure: [ host trace record: #paintEnd detail: host trace bufferFrame ]
]

{ #category : 'rendering' }
BlGtkPauseTraceHostSpace >> swapBuffers [

	super swapBuffers.
	host trace bufferReady
]
