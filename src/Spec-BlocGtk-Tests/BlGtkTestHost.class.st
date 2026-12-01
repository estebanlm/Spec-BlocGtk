"
I queue GTK host frame actions deterministically for tests. I exercise the real universe and renderer without creating native GTK widgets.
"
Class {
	#name : 'BlGtkTestHost',
	#superclass : 'BlGtkHost',
	#instVars : [
		'scheduledFrames',
		'framesRun',
		'pulsesRun'
	],
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'running' }
BlGtkTestHost >> drainFrames [

	| remaining |
	remaining := 20.
	[ scheduledFrames isNotEmpty ] whileTrue: [
			remaining = 0 ifTrue: [ self error: 'GTK frame work did not become idle' ].
			remaining := remaining - 1.
			self runNextFrame ]
]

{ #category : 'accessing' }
BlGtkTestHost >> framesRun [

	^ framesRun
]

{ #category : 'initialization' }
BlGtkTestHost >> initialize [

	super initialize.
	scheduledFrames := OrderedCollection new.
	framesRun := 0.
	pulsesRun := 0
]

{ #category : 'running' }
BlGtkTestHost >> pulse [
	pulsesRun := pulsesRun + 1.
	^ super pulse
]

{ #category : 'accessing' }
BlGtkTestHost >> pulsesRun [
	^ pulsesRun
]

{ #category : 'running' }
BlGtkTestHost >> runNextFrame [

	framesRun := framesRun + 1.
	scheduledFrames removeFirst value
]

{ #category : 'private' }
BlGtkTestHost >> scheduleFrame: aBlock [

	scheduledFrames add: aBlock
]

{ #category : 'accessing' }
BlGtkTestHost >> scheduledFrameCount [

	^ scheduledFrames size
]
