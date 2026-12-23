"
I am a file that TestOrder writes: a run, a report or a snippet. I replace a file only when it is one of the same kind that TestOrder wrote before. So a wrong path never costs the user an image, or the run that a search reads.

	(TOOutputFile at: 'report.md' asFileReference line: 3 is: 'TestOrder wrote this report.') write: [ :stream | ... ]

All the files of a kind have the same text in one of their first lines. I compare this whole line, at its place: a text of the user can speak of TestOrder too, and begin a line with the same words. A file whose name ends with `.image`, `.changes` or `.sources` is never written, whatever it holds: a changes file has the code of the user, and any line can be in it.

`check` signals a TOError when I cannot be written. A command sends it before the long work begins.
"
Class {
	#name : 'TOOutputFile',
	#superclass : 'Object',
	#instVars : [
		'file',
		'lineNumber',
		'line'
	],
	#category : 'TestOrder-Orders',
	#package : 'TestOrder',
	#tag : 'Orders'
}

{ #category : 'instance creation' }
TOOutputFile class >> at: aFileReference line: anInteger is: aString [

	^ self new setFile: aFileReference line: anInteger is: aString
]

{ #category : 'writing' }
TOOutputFile >> check [

	self isPartOfAnImage ifTrue: [
		TOError signal: file fullName , ' has the name of a file that belongs to an image. Give another name' ].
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
TOOutputFile >> isPartOfAnImage [
	"The changes file of an image holds what the user wrote, so any line can be in it. Its name says enough."

	^ #( 'image' 'changes' 'sources' ) includes: file extension asLowercase
]

{ #category : 'testing' }
TOOutputFile >> isReplaceable [
	"The other file can be large and can hold any bytes, so I read only its beginning, and do not decode it. An empty file has nothing to lose."

	| beginning |
	beginning := (file binaryReadStreamDo: [ :stream | stream next: (4000 min: file size) ]) asString.
	^ beginning isEmpty or: [ (beginning lines at: lineNumber ifAbsent: [ '' ]) = line ]
]

{ #category : 'initialization' }
TOOutputFile >> setFile: aFileReference line: anInteger is: aString [

	file := aFileReference.
	lineNumber := anInteger.
	line := aString
]

{ #category : 'writing' }
TOOutputFile >> write: aBlock [

	self check.
	file ensureDelete.
	file writeStreamDo: aBlock
]
