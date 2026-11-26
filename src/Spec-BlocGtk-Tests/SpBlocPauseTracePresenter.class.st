"
I am a temporary, bounded diagnostic fixture for the embedded GTK drag-pause investigation. I record only in-memory timing and position data, without changing the production classes.
"
Class {
	#name : 'SpBlocPauseTracePresenter',
	#superclass : 'SpBlocSpacePresenter',
	#category : 'Spec-BlocGtk-Tests',
	#package : 'Spec-BlocGtk-Tests'
}

{ #category : 'initialization' }
SpBlocPauseTracePresenter >> newSpace [

	| recorder embeddedHost |
	recorder := BlGtkPauseTrace new.
	embeddedHost := BlGtkPauseTraceHost new
		                trace: recorder;
		                yourself.
	^ BlGtkPauseTraceSpace new
		  host: embeddedHost;
		  trace: recorder;
		  yourself
]
