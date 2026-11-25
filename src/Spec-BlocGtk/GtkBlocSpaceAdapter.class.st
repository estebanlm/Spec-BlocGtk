"
I adapt SpBlocSpacePresenter to the Spec-Gtk backend.

I create an embedded BlGtkHost, attach it to the presenter's Bloc space, and open the space when my Gtk widget is mapped. I pause the Bloc pulse loop when the widget is unmapped.
"
Class {
	#name : 'GtkBlocSpaceAdapter',
	#superclass : 'GtkAdapter',
	#instVars : [
		'host'
	],
	#category : 'Spec-BlocGtk',
	#package : 'Spec-BlocGtk'
}

{ #category : 'initialization' }
GtkBlocSpaceAdapter >> addModelTo: aGtkBlocDrawingArea [

	super addModelTo: aGtkBlocDrawingArea.
	self attachSpaceTo: aGtkBlocDrawingArea.
	aGtkBlocDrawingArea
		connectMap: [ self ensureSpaceOpened ];
		connectUnmap: [ self pauseHost ].
	self presenter property: #extent whenChangedDo: [ :newExtent | aGtkBlocDrawingArea extent: newExtent ]
]

{ #category : 'private' }
GtkBlocSpaceAdapter >> attachSpaceTo: aGtkBlocDrawingArea [
	"Handle both first build and adapter rebuild while the space is still open."

	| aSpace |
	aSpace := self presenter space.

	aSpace isOpened ifTrue: [
			(aSpace host isKindOf: BlGtkHost) ifFalse: [
					aSpace close.
					aSpace settle ] ].

	(aSpace host isKindOf: BlGtkHost)
		ifTrue: [ host := aSpace host ]
		ifFalse: [
				host ifNil: [ host := BlGtkHost new ].
				aSpace host: host ].

	host view: aGtkBlocDrawingArea.

	aSpace hostSpace ifNotNil: [ :aHostSpace |
			aHostSpace isKindOf: BlGtkHostSpace ifTrue: [
					aHostSpace view: aGtkBlocDrawingArea.
					aGtkBlocDrawingArea hostSpace: aHostSpace ] ].

	aSpace isOpened ifFalse: [ aSpace setExtent: self presenter extent ].
	aGtkBlocDrawingArea extent: self presenter extent
]

{ #category : 'private' }
GtkBlocSpaceAdapter >> ensureSpaceOpened [
	"Open the space on first map; restart the pulse loop on re-map."

	| aSpace |
	host ifNil: [ ^ self ].
	aSpace := self presenter space.
	aSpace isOpened
		ifTrue: [
				host start.
				aSpace requestPulse ]
		ifFalse: [
				aSpace host: host.
				aSpace open ]
]

{ #category : 'accessing' }
GtkBlocSpaceAdapter >> host [

	^ host
]

{ #category : 'private' }
GtkBlocSpaceAdapter >> pauseHost [

	host ifNil: [ ^ self ].
	host stop
]

{ #category : 'private' }
GtkBlocSpaceAdapter >> widgetClass [

	^ GtkBlocDrawingArea
]
