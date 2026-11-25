"
I am an embedded Bloc host backed by a GtkDrawingArea.

I am not auto-selectable as Bloc's default host. A Gtk adapter creates me explicitly, assigns my view, and then opens a space on me.

I drive a BlPulseLoopHost universe and render through a BlGtkHostSpace.
"
Class {
	#name : 'BlGtkHost',
	#superclass : 'BlPulseLoopHost',
	#instVars : [
		'view'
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
		  view: view;
		  space: aSpace;
		  renderer: self newHostRenderer;
		  yourself
]

{ #category : 'api - pulse' }
BlGtkHost >> pulse [

	^ GRunLoop defer: [ super pulse ]
]

{ #category : 'accessing' }
BlGtkHost >> view [

	^ view
]

{ #category : 'accessing' }
BlGtkHost >> view: aGtkBlocDrawingArea [

	view := aGtkBlocDrawingArea
]
