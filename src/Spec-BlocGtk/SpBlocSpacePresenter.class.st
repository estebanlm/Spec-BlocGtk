"
I am a Spec presenter that renders a Bloc space.

I do not depend on Morphic or Gtk. My backend adapter is responsible for creating a Bloc host space and attaching it to my space.

Use #space to configure the Bloc scene graph, and #root as a shortcut to space root.
"
Class {
	#name : 'SpBlocSpacePresenter',
	#superclass : 'SpAbstractWidgetPresenter',
	#instVars : [
		'space'
	],
	#category : 'Spec-BlocGtk',
	#package : 'Spec-BlocGtk'
}

{ #category : 'private' }
SpBlocSpacePresenter class >> adapterName [

	^ #BlocSpaceAdapter
]

{ #category : 'api' }
SpBlocSpacePresenter class >> defaultPreferredExtent [

	^ 400 @ 300
]

{ #category : 'api' }
SpBlocSpacePresenter >> element: aBlElement [

	self root removeChildren.
	aBlElement ifNotNil: [ :anElement | self root addChild: anElement ]
]

{ #category : 'initialization' }
SpBlocSpacePresenter >> initialize [

	super initialize.
	space := self newSpace
]

{ #category : 'initialization' }
SpBlocSpacePresenter >> newSpace [

	^ BlSpace new
		  host: BlGtkHost new;
		  yourself
]

{ #category : 'api' }
SpBlocSpacePresenter >> root [

	^ self space root
]

{ #category : 'api' }
SpBlocSpacePresenter >> space [

	^ space ifNil: [ space := self newSpace ]
]
