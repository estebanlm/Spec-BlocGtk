"
I am the host space for BlGtkHost.

I own two offscreen AthensCairoSurface buffers, render into the back buffer with BARenderer, and paint the front buffer from a Gtk draw callback.

I am an embedded host space: the Gtk widget is owned by Spec, not by me.
"
Class {
	#name : 'BlGtkHostSpace',
	#superclass : 'BlHostSpace',
	#instVars : [
		'view',
		'frontSurface',
		'backSurface',
		'mutex',
		'session',
		'eventHandler'
	],
	#category : 'BlocGtk',
	#package : 'BlocGtk'
}

{ #category : 'accessing' }
BlGtkHostSpace >> backSurface [

	^ backSurface
]

{ #category : 'rendering' }
BlGtkHostSpace >> backSurfaceFor: anExtent [

	| newFront newBack |
	session == Smalltalk session ifFalse: [
			session := Smalltalk session.
			mutex critical: [
					frontSurface := nil.
					backSurface := nil ] ].

	(backSurface isNotNil and: [ backSurface extent = anExtent ]) ifTrue: [ ^ backSurface ].

	newFront := AthensCairoSurface extent: anExtent.
	newBack := AthensCairoSurface extent: anExtent.
	mutex critical: [
			frontSurface := newFront.
			backSurface := newBack ].
	^ newBack
]

{ #category : 'display' }
BlGtkHostSpace >> borderless: aBoolean [

	
]

{ #category : 'ffi' }
BlGtkHostSpace >> cairoPaint: aCairoContext [

	self ffiCall: #( void cairo_paint #( void #* aCairoContext ) ) module: CairoLibrary
]

{ #category : 'ffi' }
BlGtkHostSpace >> cairoSetSourceSurface: aCairoContext surfaceHandle: aSurfaceHandle x: x y: y [

	self
		ffiCall: #( void cairo_set_source_surface #( void #* aCairoContext #, void #* aSurfaceHandle #, double x #, double y ) )
		module: CairoLibrary
]

{ #category : 'display' }
BlGtkHostSpace >> close [

	self view: nil.
	mutex critical: [
			frontSurface := nil.
			backSurface := nil ]
]

{ #category : 'display' }
BlGtkHostSpace >> cursor: aCursor [
	"Cursor mapping is part of Milestone 2."

	
]

{ #category : 'accessing' }
BlGtkHostSpace >> densityDpi [

	^ 96.0 * self scaleFactor
]

{ #category : 'accessing' }
BlGtkHostSpace >> frontSurface [

	^ frontSurface
]

{ #category : 'display' }
BlGtkHostSpace >> fullscreen: aBoolean [

	
]

{ #category : 'display' }
BlGtkHostSpace >> fullsize: aBoolean [

	
]

{ #category : 'event handling' }
BlGtkHostSpace >> handleKeyDown: anEvent [

	eventHandler ifNotNil: [ :aHandler | aHandler handleKeyDown: anEvent ]
]

{ #category : 'event handling' }
BlGtkHostSpace >> handleKeyUp: anEvent [

	eventHandler ifNotNil: [ :aHandler | aHandler handleKeyUp: anEvent ]
]

{ #category : 'event handling' }
BlGtkHostSpace >> handleMouseDown: anEvent [

	eventHandler ifNotNil: [ :aHandler | aHandler handleMouseDown: anEvent ]
]

{ #category : 'event handling' }
BlGtkHostSpace >> handleMouseMove: anEvent [

	eventHandler ifNotNil: [ :aHandler | aHandler handleMouseMove: anEvent ]
]

{ #category : 'event handling' }
BlGtkHostSpace >> handleMouseUp: anEvent [

	eventHandler ifNotNil: [ :aHandler | aHandler handleMouseUp: anEvent ]
]

{ #category : 'event handling' }
BlGtkHostSpace >> handleScroll: anEvent [

	eventHandler ifNotNil: [ :aHandler | aHandler handleScroll: anEvent ]
]

{ #category : 'initialization' }
BlGtkHostSpace >> initialize [

	super initialize.
	mutex := Mutex new.
	eventHandler := BlGtkEventHandler new hostSpace: self
]

{ #category : 'testing' }
BlGtkHostSpace >> isValid [

	^ view isNotNil
]

{ #category : 'testing' }
BlGtkHostSpace >> isVisible [

	^ view isNotNil and: [ view isVisible ]
]

{ #category : 'rendering' }
BlGtkHostSpace >> lockSurfaceFor: damagedRectangle scaleFactor: aNumber during: aBlock [

	| logicalExtent physicalExtent back |
	logicalExtent := self logicalSize asPoint.
	physicalExtent := self physicalSize asPoint.
	(logicalExtent isZero or: [ physicalExtent isZero ]) ifTrue: [ ^ self ].

	back := self backSurfaceFor: physicalExtent.
	back drawDuring: [ :canvas | canvas surface clear ].
	renderer
		renderWith: aBlock
		pixels: back getDataPtr
		stride: back stride
		physicalRectangle: (0 @ 0 extent: physicalExtent)
		logicalRectangle: (0 @ 0 extent: logicalExtent).
	back markDirty.
	self swapBuffers.
	self requestRedraw
]

{ #category : 'geometry' }
BlGtkHostSpace >> logicalSize [

	^ (view ifNil: [ 0 @ 0 ] ifNotNil: [ :each | each lastExtent ifNil: [ 0 @ 0 ] ]) asLogicalSize
]

{ #category : 'display' }
BlGtkHostSpace >> maximize [

	
]

{ #category : 'testing' }
BlGtkHostSpace >> maximized [

	^ false
]

{ #category : 'display' }
BlGtkHostSpace >> minimize [

	
]

{ #category : 'testing' }
BlGtkHostSpace >> minimized [

	^ false
]

{ #category : 'accessing' }
BlGtkHostSpace >> mutex [

	^ mutex
]

{ #category : 'rendering' }
BlGtkHostSpace >> paintOn: aCairoContext [

	frontSurface ifNil: [ ^ self ].
	mutex critical: [
			frontSurface ifNotNil: [ :aSurface |
					aSurface flush.
					aSurface deviceScaleX: self scaleFactor y: self scaleFactor.
					self
						cairoSetSourceSurface: aCairoContext
						surfaceHandle: aSurface getHandle
						x: 0.0
						y: 0.0.
					self cairoPaint: aCairoContext ] ]
]

{ #category : 'accessing' }
BlGtkHostSpace >> physicalSize [

	^ (self logicalSize asPoint * self scaleFactor) asPhysicalSize
]

{ #category : 'accessing' }
BlGtkHostSpace >> position [

	^ 0 @ 0
]

{ #category : 'accessing' }
BlGtkHostSpace >> position: aPoint [
	"Embedded host: position is controlled by the containing Gtk layout."

	
]

{ #category : 'display' }
BlGtkHostSpace >> requestRedraw [

	view ifNil: [ ^ self ].
	GRunLoop defer: [ view ifNotNil: [ :aView | aView queueDraw ] ]
]

{ #category : 'display' }
BlGtkHostSpace >> resizable: aBoolean [

	
]

{ #category : 'accessing' }
BlGtkHostSpace >> scaleFactor [

	^ view ifNil: [ 1 ] ifNotNil: [ :aView | aView scaleFactor ]
]

{ #category : 'display' }
BlGtkHostSpace >> show [

	self requestRedraw
]

{ #category : 'events' }
BlGtkHostSpace >> spaceResizedTo: anExtent [

	space ifNil: [ ^ self ].
	self enqueueEvent: (BlSpaceResizedEvent new
			 extent: anExtent;
			 yourself)
]

{ #category : 'rendering' }
BlGtkHostSpace >> swapBuffers [

	mutex critical: [
			| tmp |
			tmp := frontSurface.
			frontSurface := backSurface.
			backSurface := tmp ]
]

{ #category : 'display' }
BlGtkHostSpace >> title: aString [

	
]

{ #category : 'display' }
BlGtkHostSpace >> toFront [

	
]

{ #category : 'accessing' }
BlGtkHostSpace >> view [

	^ view
]

{ #category : 'accessing' }
BlGtkHostSpace >> view: aGtkBlocDrawingArea [

	view == aGtkBlocDrawingArea ifTrue: [ ^ self ].
	view ifNotNil: [ :each | each hostSpace: nil ].
	view := aGtkBlocDrawingArea.
	view ifNotNil: [ :each | each hostSpace: self ]
]

{ #category : 'display' }
BlGtkHostSpace >> windowExtent: anExtent [

	view ifNotNil: [ :aView | aView extent: anExtent ]
]
