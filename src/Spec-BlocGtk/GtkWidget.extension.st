Extension { #name : 'GtkWidget' }

{ #category : '*Spec-BlocGtk' }
GtkWidget >> connectMap: aBlock [

	self connect: 'map' do: aBlock
]
