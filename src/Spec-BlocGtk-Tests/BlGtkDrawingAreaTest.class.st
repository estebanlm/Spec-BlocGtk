"
I test the drawing area's image-side resize and paint responsibilities without allocating native GTK widgets.
"
Class {
	#name : 'BlGtkDrawingAreaTest',
	#superclass : 'TestCase',
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'tests' }
BlGtkDrawingAreaTest >> testDrawOnlyPaintsCompletedBuffer [

	| drawingArea recorder |
	drawingArea := GtkBlocDrawingArea basicNew.
	recorder := BlGtkPaintRecorder new.
	(GtkBlocDrawingArea slotNamed: #hostSpace) write: recorder to: drawingArea.
	drawingArea basicDraw: nil extent: 320 @ 240.
	self assert: recorder paintCount equals: 1.
	self assert: drawingArea lastExtent isNil
]

{ #category : 'tests' }
BlGtkDrawingAreaTest >> testDrawWithoutHostSpaceDoesNotBootstrap [

	| drawingArea |
	drawingArea := GtkBlocDrawingArea basicNew.
	drawingArea basicDraw: nil extent: 320 @ 240.
	self assert: drawingArea hostSpace isNil.
	self assert: drawingArea lastExtent isNil
]

{ #category : 'tests' }
BlGtkDrawingAreaTest >> testResizeIsRememberedBeforeHostSpaceExists [

	| drawingArea |
	drawingArea := GtkBlocDrawingArea basicNew.
	drawingArea updateExtent: 320 @ 240.
	self assert: drawingArea lastExtent equals: 320 @ 240.
	self assert: drawingArea hostSpace isNil
]
