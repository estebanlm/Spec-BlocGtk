"
I am a GtkDrawingArea that displays a BlGtkHostSpace.

I forward my draw callback to the host space and notify it when my allocated extent changes.
"
Class {
	#name : 'GtkBlocDrawingArea',
	#superclass : 'GtkDrawingArea',
	#instVars : [
		'hostSpace',
		'lastExtent'
	],
	#category : 'BlocGtk',
	#package : 'BlocGtk'
}

{ #category : 'instance creation' }
GtkBlocDrawingArea class >> drawingAreaNew [

	^ self ffiCall: #( GtkBlocDrawingArea *gtk_drawing_area_new () )
]

{ #category : 'drawing' }
GtkBlocDrawingArea >> basicDraw: cr extent: anExtent [
	"Render the Bloc front buffer and notify a size change."

	hostSpace ifNil: [ ^ self ].
	anExtent ~= lastExtent ifTrue: [
			lastExtent := anExtent.
			hostSpace spaceResizedTo: anExtent ].
	hostSpace paintOn: cr
]

{ #category : 'accessing' }
GtkBlocDrawingArea >> hostSpace [

	^ hostSpace
]

{ #category : 'accessing' }
GtkBlocDrawingArea >> hostSpace: aBlGtkHostSpace [

	hostSpace := aBlGtkHostSpace
]

{ #category : 'signals' }
GtkBlocDrawingArea >> newDrawFunction [

	^ GCallback
		  signature: #( void #( void #* widget #, void #* cr #, int width #, int height #, gpointer user_data ) )
		  block: [ :widget :cr :width :height :user_data | self basicDraw: cr extent: width @ height ]
]
