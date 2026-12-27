"
I choose in which order a folder lists its files: `sorted` by name, or `backwards`.

	TOFolderOrderChange value: 'backwards' source: 'folder' steps: 'all'
"
Class {
	#name : 'TOFolderOrderChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOFolderOrderChange class >> candidatesFrom: aSight [

	^ (aSight sees: 'folder')
		  ifTrue: [ #( 'sorted' 'backwards' ) collect: [ :each | self value: each source: 'folder' steps: 'all' ] ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'accessing' }
TOFolderOrderChange class >> kind [

	^ 'folder'
]

{ #category : 'describing' }
TOFolderOrderChange >> description [

	^ 'The files come in the order of their names{1}{2}.' format: {
			  (value = 'backwards'
				   ifTrue: [ ', the last one first' ]
				   ifFalse: [ '' ]).
			  (steps = 'all'
				   ifTrue: [ '' ]
				   ifFalse: [ ' when the folder is listed at the step ' , steps ]) }
]

{ #category : 'describing' }
TOFolderOrderChange >> howItHappens [

	^ 'Each file system has its own order: sorted by name, by the time when a file was made, or by a hash.'
]

{ #category : 'describing' }
TOFolderOrderChange >> repair [

	^ 'Sort the files before their order matters, or compare without the order.'
]

{ #category : 'accessing' }
TOFolderOrderChange >> selector [

	^ #order:during:
]

{ #category : 'describing' }
TOFolderOrderChange >> sideEffects [

	^ 'All folders that the test lists have the other order, as far as they are among the steps.'
]

{ #category : 'describing' }
TOFolderOrderChange >> title [

	^ 'the order in which a folder lists its files'
]
