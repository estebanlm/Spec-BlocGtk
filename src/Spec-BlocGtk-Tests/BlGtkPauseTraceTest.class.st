"
I am a temporary, bounded diagnostic fixture for the embedded GTK drag-pause investigation. I record only in-memory timing and position data, without changing the production classes.
"
Class {
	#name : 'BlGtkPauseTraceTest',
	#superclass : 'TestCase',
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'tests' }
BlGtkPauseTraceTest >> testProbeRendersWithoutNativeWidgets [

	| presenter host view |
	presenter := SpBlocPauseTracePresenter new.
	host := presenter space host.
	view := BlGtkHostViewStub new.
	host view: view.
	[
		host trace start.
		presenter root addChild: (BlElement new
				 extent: 40 @ 40;
				 background: Color red;
				 yourself).
		presenter space open.
		presenter space settle.
		self assert: presenter space hostSpace frontSurface isNotNil.
		host trace stop.
		self assert: host trace recordedRows isNotEmpty.
		self assert: host trace dropped equals: 0 ] ensure: [
			presenter space close.
			self waitForClose: presenter space.
			host view: nil ]
]

{ #category : 'tests' }
BlGtkPauseTraceTest >> testRecorderIsBoundedAndStops [

	| recorder |
	recorder := BlGtkPauseTrace new.
	recorder start.
	50010 timesRepeat: [ recorder record: #test detail: nil ].
	self assert: recorder recordedRows size equals: 50000.
	self assert: recorder dropped equals: 10.
	recorder stop.
	recorder record: #test detail: nil.
	self assert: recorder dropped equals: 10
]

{ #category : 'support' }
BlGtkPauseTraceTest >> waitForClose: aSpace [

	| deadline |
	deadline := Time millisecondClockValue + 2000.
	[ aSpace hostSpace isNotNil ] whileTrue: [
			Time millisecondClockValue > deadline ifTrue: [ self error: 'Timed out closing probe space' ].
			(Delay forMilliseconds: 5) wait ]
]
