"
I am a non-native drawing area for embedded-host tests. I retain extent and host-space state, record redraw requests, and let tests emit map and unmap events.
"
Class {
	#name : 'BlGtkHostViewStub',
	#superclass : 'GtkBlocDrawingAreaStub',
	#instVars : [
		'queueDrawCount',
		'mapAction',
		'unmapAction'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'signals' }
BlGtkHostViewStub >> connectMap: aBlock [

	mapAction := aBlock
]

{ #category : 'signals' }
BlGtkHostViewStub >> connectUnmap: aBlock [

	unmapAction := aBlock
]

{ #category : 'signals' }
BlGtkHostViewStub >> emitMap [

	mapAction value
]

{ #category : 'signals' }
BlGtkHostViewStub >> emitUnmap [

	unmapAction value
]

{ #category : 'initialization' }
BlGtkHostViewStub >> initialize [

	super initialize.
	queueDrawCount := 0
]

{ #category : 'testing' }
BlGtkHostViewStub >> isVisible [

	^ true
]

{ #category : 'drawing' }
BlGtkHostViewStub >> queueDraw [

	queueDrawCount := queueDrawCount + 1
]

{ #category : 'accessing' }
BlGtkHostViewStub >> queueDrawCount [

	^ queueDrawCount
]
