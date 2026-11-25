Class {
	#name : 'GtkBlocDrawingAreaStub',
	#superclass : 'Object',
	#instVars : [
		'size',
		'hostSpace'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'accessing' }
GtkBlocDrawingAreaStub >> hostSpace [

	^ hostSpace
]

{ #category : 'accessing' }
GtkBlocDrawingAreaStub >> hostSpace: aBlGtkHostSpace [

	hostSpace := aBlGtkHostSpace
]

{ #category : 'testing' }
GtkBlocDrawingAreaStub >> isVisible [

	^ true
]

{ #category : 'drawing' }
GtkBlocDrawingAreaStub >> queueDraw [

	^ self
]

{ #category : 'accessing' }
GtkBlocDrawingAreaStub >> scaleFactor [

	^ 1
]

{ #category : 'accessing' }
GtkBlocDrawingAreaStub >> size [

	^ size ifNil: [ 400 @ 300 ]
]

{ #category : 'accessing' }
GtkBlocDrawingAreaStub >> size: aPoint [

	size := aPoint
]
