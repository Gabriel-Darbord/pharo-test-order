"
I am a file that TestOrder writes: a run, a report or a snippet. I replace a file only when it is one of the same kind that TestOrder wrote before. So a wrong path never costs the user an image, or the run that a search reads.

	(TOOutputFile at: 'all.run' asFileReference mark: 'test-order-run') write: [ :stream | ... ]

`mark` is how one of the first three lines of each file of the kind begins. `check` signals a TOError when I cannot be written. A command sends it before the long work begins.
"
Class {
	#name : 'TOOutputFile',
	#superclass : 'Object',
	#instVars : [
		'file',
		'mark'
	],
	#category : 'TestOrder-Orders',
	#package : 'TestOrder',
	#tag : 'Orders'
}

{ #category : 'instance creation' }
TOOutputFile class >> at: aFileReference mark: aString [

	^ self new setFile: aFileReference mark: aString
]

{ #category : 'writing' }
TOOutputFile >> check [

	file parent exists ifFalse: [ TOError signal: 'There is no folder ' , file parent fullName ].
	file exists ifFalse: [ ^ self ].
	file isDirectory ifTrue: [ TOError signal: file fullName , ' is a folder' ].
	self isReplaceable ifFalse: [
		TOError signal: file fullName , ' is already there, and TestOrder did not write it as a file of this kind. Give another name' ]
]

{ #category : 'accessing' }
TOOutputFile >> file [

	^ file
]

{ #category : 'testing' }
TOOutputFile >> isReplaceable [
	"The other file can be large and can hold any bytes, so I read only its beginning, and do not decode it. An empty file has nothing to lose."

	| beginning |
	beginning := (file binaryReadStreamDo: [ :stream | stream next: (4000 min: file size) ]) asString.
	^ beginning isEmpty or: [ (beginning lines first: (3 min: beginning lines size)) anySatisfy: [ :each | each beginsWith: mark ] ]
]

{ #category : 'initialization' }
TOOutputFile >> setFile: aFileReference mark: aString [

	file := aFileReference.
	mark := aString
]

{ #category : 'writing' }
TOOutputFile >> write: aBlock [

	self check.
	file ensureDelete.
	file writeStreamDo: aBlock
]
