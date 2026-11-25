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

{ #category : 'initialization' }
GtkBlocDrawingArea >> attachEventControllers [

	self addPrimaryButtonPressEvent: [ :anEvent | self handleMouseDown: anEvent ].
	self addPrimaryButtonReleaseEvent: [ :anEvent | self handleMouseUp: anEvent ].
	self addGestureClickWith: [ :gesture |
			gesture beButtonMiddle.
			gesture
				connectPressed: [ :anEvent |
						anEvent beMiddleButton.
						self handleMouseDown: anEvent ];
				connectReleased: [ :anEvent |
						anEvent beMiddleButton.
						self handleMouseUp: anEvent ] ].
	self addGestureClickWith: [ :gesture |
			gesture beButtonSecondary.
			gesture
				connectPressed: [ :anEvent |
						anEvent beSecondaryButton.
						self handleMouseDown: anEvent ];
				connectReleased: [ :anEvent |
						anEvent beSecondaryButton.
						self handleMouseUp: anEvent ] ].
	self addMotionEvent: [ :anEvent | self handleMouseMove: anEvent ].
	self addKeyEventControllerWith: [ :controller |
			controller
				connectKeyPressed: [ :anEvent | self handleKeyDown: anEvent ];
				connectKeyReleased: [ :anEvent | self handleKeyUp: anEvent ] ].
	self addEventControllerScrollWith: [ :controller |
			controller flags: GtkEventControllerScrollFlags GTK_EVENT_CONTROLLER_SCROLL_BOTH_AXES.
			controller connectScroll: [ :anEvent | self handleScroll: anEvent ] ]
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

{ #category : 'event handling' }
GtkBlocDrawingArea >> handleKeyDown: anEvent [

	hostSpace ifNotNil: [ :aHostSpace | aHostSpace handleKeyDown: anEvent ].
	^ false
]

{ #category : 'event handling' }
GtkBlocDrawingArea >> handleKeyUp: anEvent [

	hostSpace ifNotNil: [ :aHostSpace | aHostSpace handleKeyUp: anEvent ].
	^ false
]

{ #category : 'event handling' }
GtkBlocDrawingArea >> handleMouseDown: anEvent [

	self grabFocus.
	hostSpace ifNotNil: [ :aHostSpace | aHostSpace handleMouseDown: anEvent ]
]

{ #category : 'event handling' }
GtkBlocDrawingArea >> handleMouseMove: anEvent [

	hostSpace ifNotNil: [ :aHostSpace | aHostSpace handleMouseMove: anEvent ]
]

{ #category : 'event handling' }
GtkBlocDrawingArea >> handleMouseUp: anEvent [

	hostSpace ifNotNil: [ :aHostSpace | aHostSpace handleMouseUp: anEvent ]
]

{ #category : 'event handling' }
GtkBlocDrawingArea >> handleScroll: anEvent [

	hostSpace ifNotNil: [ :aHostSpace | aHostSpace handleScroll: anEvent ].
	^ false
]

{ #category : 'accessing' }
GtkBlocDrawingArea >> hostSpace [

	^ hostSpace
]

{ #category : 'accessing' }
GtkBlocDrawingArea >> hostSpace: aBlGtkHostSpace [

	hostSpace := aBlGtkHostSpace
]

{ #category : 'initialization' }
GtkBlocDrawingArea >> initialize [

	super initialize.
	self focusable: true.
	self focusOnClick: true.
	self attachEventControllers
]

{ #category : 'signals' }
GtkBlocDrawingArea >> newDrawFunction [

	^ GCallback
		  signature: #(void (void *widget, void *cr, int width, int height, gpointer user_data ) )
		  block: [ :widget :cr :width :height :user_data | self basicDraw: cr extent: width @ height ]
]
