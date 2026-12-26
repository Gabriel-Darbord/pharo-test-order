"
I am what the reports of this package share: a text in Markdown with a title, sections and items. My subclasses write the text of one kind of result with `writeOn:`.

	(TOReport on: anInvestigation) contents
	(TOCauseReport on: aCauseSearch) writeOn: aStream

My third line says who wrote the file. A report replaces only a file that has this line: see `outputAt:` on my class side.
"
Class {
	#name : 'TOMarkdownReport',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'TestOrder-Use',
	#package : 'TestOrder',
	#tag : 'Use'
}

{ #category : 'files' }
TOMarkdownReport class >> outputAt: aFileReference [
	"Answer the file for a report. It replaces only the file of another report."

	^ TOOutputFile at: aFileReference line: 3 is: self thirdLine
]

{ #category : 'files' }
TOMarkdownReport class >> thirdLine [
	"The first line is the title, and the second one is empty."

	^ 'TestOrder wrote this report.'
]

{ #category : 'private' }
TOMarkdownReport >> code: aString [
	"A name or a source can hold a back quote, which would end the code too early, and a line end."

	| text |
	text := ' ' join: aString lines.
	^ ((text includes: $`)
		   ifTrue: [ '`` {1} ``' ]
		   ifFalse: [ '`{1}`' ]) format: { text }
]

{ #category : 'accessing' }
TOMarkdownReport >> contents [

	^ String streamContents: [ :aStream | self writeOn: aStream ]
]

{ #category : 'private' }
TOMarkdownReport >> item: aString [

	stream << '- '.
	self line: aString
]

{ #category : 'private' }
TOMarkdownReport >> line: aString [

	stream
		<< aString;
		lf
]

{ #category : 'private' }
TOMarkdownReport >> section: aString [

	stream
		lf;
		<< '## '.
	self line: aString.
	stream lf
]

{ #category : 'private' }
TOMarkdownReport >> textOf: aFailure [

	^ aFailure messageText ifEmpty: [ aFailure exceptionName ] ifNotEmpty: [ :text |
			  '{1}, {2}' format: {
					  aFailure exceptionName.
					  (self code: text lines first) } ]
]

{ #category : 'writing' }
TOMarkdownReport >> writeOn: aStream [

	self subclassResponsibility
]
