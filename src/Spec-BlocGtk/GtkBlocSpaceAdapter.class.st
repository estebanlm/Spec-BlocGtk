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

{ #category : 'building' }
GtkBlocSpaceAdapter >> addModelTo: aGtkBlocDrawingArea [

	super addModelTo: aGtkBlocDrawingArea.
	self attachSpaceTo: aGtkBlocDrawingArea.
	aGtkBlocDrawingArea
		connectMap: [
			self attachSpaceTo: aGtkBlocDrawingArea.
			self ensureSpaceOpened ];
		connectUnmap: [ 
			self pauseHost ].
	self presenter property: #extent whenChangedDo: [ :newExtent | aGtkBlocDrawingArea extent: newExtent ].
	self ensureSpaceOpened
]

{ #category : 'private' }
GtkBlocSpaceAdapter >> attachSpaceTo: aGtkBlocDrawingArea [

	| embeddedSpace |
	embeddedSpace := self presenter space.
	host := embeddedSpace host.
	(host isKindOf: BlGtkHost) ifFalse: [ self error: 'An embedded GTK presenter requires its own GTK host' ].
	host view: aGtkBlocDrawingArea.
	embeddedSpace hostSpace ifNotNil: [ :each | each view: aGtkBlocDrawingArea ].
	(embeddedSpace isOpened or: [ embeddedSpace isOpening ]) ifFalse: [ embeddedSpace setExtent: self presenter extent ].
	aGtkBlocDrawingArea extent: self presenter extent
]

{ #category : 'private' }
GtkBlocSpaceAdapter >> ensureSpaceOpened [
	"Queue opening independently of map and draw callbacks."

	| embeddedSpace |
	host ifNil: [ ^ self ].
	host view ifNil: [ ^ self ].
	embeddedSpace := self presenter space.
	embeddedSpace isClosing ifTrue: [ ^ host defer: [ self ensureSpaceOpened ] ].
	(embeddedSpace isOpened or: [ embeddedSpace isOpening ])
		ifTrue: [ embeddedSpace requestPulse ]
		ifFalse: [
				embeddedSpace host: host.
				embeddedSpace open ]
]

{ #category : 'accessing' }
GtkBlocSpaceAdapter >> host [

	^ host
]

{ #category : 'private' }
GtkBlocSpaceAdapter >> pauseHost [
	"Detach native widgets before queued lifecycle work can run after unmap."

	| embeddedSpace |
	host ifNil: [ ^ self ].
	embeddedSpace := self presenter space.
	(embeddedSpace isOpened or: [ embeddedSpace isOpening ]) ifTrue: [ embeddedSpace close ].
	embeddedSpace hostSpace ifNotNil: [ :each | each view: nil ].
	host view: nil
]

{ #category : 'private' }
GtkBlocSpaceAdapter >> widgetClass [

	^ GtkBlocDrawingArea
]
