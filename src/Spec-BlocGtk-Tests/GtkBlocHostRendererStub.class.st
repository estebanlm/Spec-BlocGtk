"
I render a fixed block into a BlGtkHostSpace back surface for tests that must avoid the Alexandrie renderer.
"
Class {
	#name : 'GtkBlocHostRendererStub',
	#superclass : 'Object',
	#instVars : [
		'drawBlock'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'accessing' }
GtkBlocHostRendererStub >> drawBlock [

	^ drawBlock
]

{ #category : 'accessing' }
GtkBlocHostRendererStub >> drawBlock: aBlock [

	drawBlock := aBlock
]

{ #category : 'rendering' }
GtkBlocHostRendererStub >> renderWith: aBlock pixels: pixels stride: stride physicalRectangle: physicalRectangle logicalRectangle: logicalRectangle [

	drawBlock value
]
