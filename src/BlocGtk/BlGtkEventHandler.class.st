"
I translate Gtk simulated input events into Bloc events for a BlGtkHostSpace.
"
Class {
	#name : 'BlGtkEventHandler',
	#superclass : 'Object',
	#instVars : [
		'hostSpace',
		'lastPosition'
	],
	#category : 'BlocGtk',
	#package : 'BlocGtk'
}

{ #category : 'converting' }
BlGtkEventHandler >> buttonFor: anEvent [

	| buttonNumber |
	buttonNumber := anEvent button ifNil: [ 1 ].
	buttonNumber = 1 ifTrue: [ ^ BlMouseButton primary ].
	buttonNumber = 2 ifTrue: [ ^ BlMouseButton middle ].
	buttonNumber = 3 ifTrue: [ ^ BlMouseButton secondary ].
	^ BlMouseButton code: buttonNumber
]

{ #category : 'event handling' }
BlGtkEventHandler >> enqueue: aBlocEvent [

	hostSpace ifNotNil: [ :aHostSpace | aHostSpace enqueueEvent: aBlocEvent ]
]

{ #category : 'event handling' }
BlGtkEventHandler >> handleKeyDown: anEvent [

	| aBlocEvent |
	aBlocEvent := BlKeyDownEvent new
		              key: anEvent key;
		              scanCode: anEvent scanCode;
		              modifiers: (self modifiersFor: anEvent);
		              yourself.
	self enqueue: aBlocEvent
]

{ #category : 'event handling' }
BlGtkEventHandler >> handleKeyUp: anEvent [

	| aBlocEvent |
	aBlocEvent := BlKeyUpEvent new
		              key: anEvent key;
		              scanCode: anEvent scanCode;
		              modifiers: (self modifiersFor: anEvent);
		              yourself.
	self enqueue: aBlocEvent
]

{ #category : 'event handling' }
BlGtkEventHandler >> handleMouseDown: anEvent [

	| button aBlocEvent |
	button := self buttonFor: anEvent.
	aBlocEvent := button mouseDownEventClass new
		              position: anEvent position;
		              button: button;
		              modifiers: (self modifiersFor: anEvent);
		              yourself.
	lastPosition := anEvent position.
	self enqueue: aBlocEvent
]

{ #category : 'event handling' }
BlGtkEventHandler >> handleMouseMove: anEvent [

	| position delta aBlocEvent |
	position := anEvent position.
	delta := lastPosition ifNil: [ 0 @ 0 ] ifNotNil: [ :previousPosition | position - previousPosition ].
	lastPosition := position.
	aBlocEvent := BlMouseMoveEvent new
		              position: position;
		              delta: delta;
		              modifiers: (self modifiersFor: anEvent);
		              yourself.
	self enqueue: aBlocEvent
]

{ #category : 'event handling' }
BlGtkEventHandler >> handleMouseUp: anEvent [

	| button aBlocEvent |
	button := self buttonFor: anEvent.
	aBlocEvent := button mouseUpEventClass new
		              position: anEvent position;
		              button: button;
		              modifiers: (self modifiersFor: anEvent);
		              yourself.
	self enqueue: aBlocEvent
]

{ #category : 'event handling' }
BlGtkEventHandler >> handleScroll: anEvent [

	| aBlocEvent |
	aBlocEvent := BlMouseWheelEvent new
		              position: (lastPosition ifNil: [ 0 @ 0 ]);
		              vector: (BlVector x: anEvent dx y: anEvent dy);
		              yourself.
	self enqueue: aBlocEvent
]

{ #category : 'accessing' }
BlGtkEventHandler >> hostSpace [

	^ hostSpace
]

{ #category : 'accessing' }
BlGtkEventHandler >> hostSpace: aBlGtkHostSpace [

	hostSpace := aBlGtkHostSpace
]

{ #category : 'accessing' }
BlGtkEventHandler >> lastPosition [

	^ lastPosition
]

{ #category : 'accessing' }
BlGtkEventHandler >> lastPosition: aPoint [

	lastPosition := aPoint
]

{ #category : 'converting' }
BlGtkEventHandler >> modifiersFor: anEvent [

	| state bits |
	state := anEvent modifierState.
	bits := state ifNil: [ 0 ] ifNotNil: [ :value |
			        (value respondsTo: #value)
				        ifTrue: [ value value ]
				        ifFalse: [ value ] ].
	^ BlKeyModifiers
		  shift: (bits bitAnd: GdkModifierType GDK_SHIFT_MASK value) ~= 0
		  ctrl: (bits bitAnd: GdkModifierType GDK_CONTROL_MASK value) ~= 0
		  alt: (bits bitAnd: GdkModifierType GDK_MOD1_MASK value) ~= 0
		  cmd: ((bits bitAnd: GdkModifierType GDK_SUPER_MASK value) ~= 0 or: [
				   OSPlatform current isMacOS and: [ (bits bitAnd: GdkModifierType GDK_META_MASK value) ~= 0 ] ])
]
