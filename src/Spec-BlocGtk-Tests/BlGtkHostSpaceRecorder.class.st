"
I record Bloc events enqueued by a BlGtkEventHandler in tests.
"
Class {
	#name : 'BlGtkHostSpaceRecorder',
	#superclass : 'Object',
	#instVars : [
		'events'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'accessing' }
BlGtkHostSpaceRecorder >> enqueueEvent: aBlocEvent [

	events add: aBlocEvent
]

{ #category : 'accessing' }
BlGtkHostSpaceRecorder >> events [

	^ events
]

{ #category : 'initialization' }
BlGtkHostSpaceRecorder >> initialize [

	super initialize.
	events := OrderedCollection new
]
