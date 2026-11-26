"
I record paint requests from a drawing area without using a native Cairo context.
"
Class {
	#name : 'BlGtkPaintRecorder',
	#superclass : 'Object',
	#instVars : [
		'paintCount'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'accessing' }
BlGtkPaintRecorder >> paintCount [

	^ paintCount ifNil: [ 0 ]
]

{ #category : 'drawing' }
BlGtkPaintRecorder >> paintOn: aContext [

	paintCount := self paintCount + 1
]
