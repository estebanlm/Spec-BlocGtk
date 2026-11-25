"
I test the translation of Gtk simulated input events into Bloc events.
"
Class {
	#name : 'BlGtkEventHandlerTest',
	#superclass : 'TestCase',
	#instVars : [
		'handler',
		'hostSpace'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'support' }
BlGtkEventHandlerTest >> motionAt: aPoint [

	| anEvent |
	anEvent := GdkSimulatedMotionEvent newController: nil position: aPoint.
	anEvent modifierState: (GdkModifierType newValue: 0).
	^ anEvent
]

{ #category : 'support' }
BlGtkEventHandlerTest >> primaryPressAt: aPoint [

	| anEvent |
	anEvent := GdkSimulatedButtonPressEvent new.
	anEvent position: aPoint.
	anEvent numberPress: 1.
	anEvent bePrimaryButton.
	anEvent modifierState: (GdkModifierType newValue: 0).
	^ anEvent
]

{ #category : 'support' }
BlGtkEventHandlerTest >> primaryReleaseAt: aPoint [

	| anEvent |
	anEvent := GdkSimulatedButtonReleaseEvent new.
	anEvent position: aPoint.
	anEvent numberPress: 1.
	anEvent bePrimaryButton.
	anEvent modifierState: (GdkModifierType newValue: 0).
	^ anEvent
]

{ #category : 'support' }
BlGtkEventHandlerTest >> scrollDx: aNumber dy: anotherNumber [

	| anEvent |
	anEvent := GdkSimulatedScrollEvent new.
	anEvent dx: aNumber.
	anEvent dy: anotherNumber.
	anEvent modifierState: (GdkModifierType newValue: 0).
	^ anEvent
]

{ #category : 'running' }
BlGtkEventHandlerTest >> setUp [

	super setUp.
	handler := BlGtkEventHandler new.
	hostSpace := BlGtkHostSpaceRecorder new.
	handler hostSpace: hostSpace
]

{ #category : 'tests' }
BlGtkEventHandlerTest >> testKeyDown [

	| anEvent |
	handler handleKeyDown: (GdkSimulatedKeyPressEvent
			 newCharacter: $a
			 shift: false
			 meta: false
			 control: false
			 option: false).
	anEvent := hostSpace events first.
	self assert: (anEvent isKindOf: BlKeyDownEvent).
	self assert: anEvent key isNotNil.
	self assert: anEvent scanCode isNotNil
]

{ #category : 'tests' }
BlGtkEventHandlerTest >> testKeyUp [

	| anEvent |
	handler handleKeyUp: (GdkSimulatedKeyReleaseEvent
			 newCharacter: $a
			 shift: false
			 meta: false
			 control: false
			 option: false).
	anEvent := hostSpace events first.
	self assert: (anEvent isKindOf: BlKeyUpEvent).
	self assert: anEvent key isNotNil.
	self assert: anEvent scanCode isNotNil
]

{ #category : 'tests' }
BlGtkEventHandlerTest >> testMouseMoveTracksDelta [

	| anEvent |
	handler handleMouseDown: (self primaryPressAt: 10 @ 10).
	handler handleMouseMove: (self motionAt: 30 @ 40).
	anEvent := hostSpace events last.
	self assert: (anEvent isKindOf: BlMouseMoveEvent).
	self assert: anEvent position equals: 30 @ 40.
	self assert: anEvent delta equals: 20 @ 30
]

{ #category : 'tests' }
BlGtkEventHandlerTest >> testPrimaryMouseDown [

	| anEvent |
	handler handleMouseDown: (self primaryPressAt: 10 @ 20).
	self assert: hostSpace events size equals: 1.
	anEvent := hostSpace events first.
	self assert: (anEvent isKindOf: BlMouseDownEvent).
	self assert: anEvent position equals: 10 @ 20.
	self assert: anEvent button = BlMouseButton primary
]

{ #category : 'tests' }
BlGtkEventHandlerTest >> testPrimaryMouseUp [

	| anEvent |
	handler handleMouseUp: (self primaryReleaseAt: 30 @ 40).
	self assert: hostSpace events size equals: 1.
	anEvent := hostSpace events first.
	self assert: (anEvent isKindOf: BlMouseUpEvent).
	self assert: anEvent position equals: 30 @ 40.
	self assert: anEvent button = BlMouseButton primary
]

{ #category : 'tests' }
BlGtkEventHandlerTest >> testScroll [

	| anEvent |
	handler handleScroll: (self scrollDx: 2 dy: -3).
	anEvent := hostSpace events first.
	self assert: (anEvent isKindOf: BlMouseWheelEvent).
	self assert: anEvent vector x equals: 2.
	self assert: anEvent vector y equals: -3
]
