"
I paint the completed buffer of an embedded BlGtkHostSpace.

GTK resize signals cache the allocated extent and enqueue Bloc resize events. Frame and lifecycle work runs separately in the host frame worker. My draw callback only paints, and input controllers forward GTK events to Bloc.
"
Class {
	#name : 'GtkBlocDrawingArea',
	#superclass : 'GtkDrawingArea',
	#instVars : [
		'hostSpace',
		'lastExtent',
		'eventControllersAttached'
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
GtkBlocDrawingArea >> basicDraw: cairoContext extent: extentPoint [
	"Only paint a completed buffer. Lifecycle and frame work run in the host frame worker."

	hostSpace ifNotNil: [ :each | each paintOn: cairoContext ]
]

{ #category : 'initialization' }
GtkBlocDrawingArea >> connectToSignals [

	super connectToSignals.
	self
		connect: 'resize'
		signature: #( void #( void #* widget #, int width #, int height #, gpointer user_data ) )
		do: [ :widget :width :height :userData | self updateExtent: width @ height ]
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

	hostSpace := aBlGtkHostSpace.
	hostSpace ifNil: [ ^ self ].
	eventControllersAttached == true ifFalse: [
			self focusable: true.
			self focusOnClick: true.
			self attachEventControllers.
			eventControllersAttached := true ].
	lastExtent ifNotNil: [ hostSpace spaceResizedTo: lastExtent ]
]

{ #category : 'accessing' }
GtkBlocDrawingArea >> lastExtent [

	^ lastExtent
]

{ #category : 'signals' }
GtkBlocDrawingArea >> newDrawFunction [

	^ GCallback
		  signature: #(void (void *widget, void *cr, int width, int height, gpointer user_data ) )
		  block: [ :widget :cr :width :height :user_data | self basicDraw: cr extent: width @ height ]
]

{ #category : 'geometry' }
GtkBlocDrawingArea >> updateExtent: aPoint [

	lastExtent = aPoint ifTrue: [ ^ self ].
	lastExtent := aPoint.
	hostSpace ifNotNil: [ :each | each spaceResizedTo: aPoint ]
]
