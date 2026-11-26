Extension { #name : 'GtkWidget' }

{ #category : '*Spec-BlocGtk' }
GtkWidget >> connectMap: aBlock [

	self connect: 'map' do: aBlock
]

{ #category : '*Spec-BlocGtk' }
GtkWidget >> isMapped [

	^ self ffiCall: #(gboolean gtk_widget_get_mapped (self))
]
