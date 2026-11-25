"
I am the baseline for the Spec-BlocGtk project.

I load the embedded Bloc host for Gtk, the Spec presenter/adapter, and their tests.
"
Class {
	#name : 'BaselineOfSpecBlocGtk',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfSpecBlocGtk',
	#package : 'BaselineOfSpecBlocGtk'
}

{ #category : 'initialization' }
BaselineOfSpecBlocGtk >> baseline: spec [
	<baseline>
	spec for: #common do: [
			spec
				package: 'BlocGtk';
				package: 'Spec-BlocGtk' with: [ spec requires: #( 'BlocGtk') ];
				package: 'Spec-BlocGtk-Tests' with: [ spec requires: #( 'Spec-BlocGtk' ) ].
			spec group: 'Core' with: #( 'BlocGtk' 'Spec-BlocGtk' ).
			spec group: 'Tests' with: #( 'Spec-BlocGtk-Tests' ).
			spec group: 'default' with: #( 'Core' 'Tests' ) ]
]
