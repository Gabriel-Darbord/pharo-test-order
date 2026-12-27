"
I write the code that makes a test fail under a change, for an image that has only SUnit and the test.

	(TOCauseSnippet order: anOrder) change: aChange; source

The code is a list of blocks. Each of them is a method of TOChangeScript: only those that this change needs are there.
"
Class {
	#name : 'TOCauseSnippet',
	#superclass : 'TOSnippet',
	#instVars : [
		'change'
	],
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'accessing' }
TOCauseSnippet class >> secondLine [

	^ 'TestOrder wrote this code. Run it in an image that has the test, and only for this. The methods of the system that it replaces come back at the end.'
]

{ #category : 'accessing' }
TOCauseSnippet >> change: aChange [

	change := aChange
]

{ #category : 'accessing' }
TOCauseSnippet >> changesOf: aSuite [
	"See TOPlan>>changesOf:."

	^ { change }
]

{ #category : 'writing' }
TOCauseSnippet >> comment [

	^ '"The result of {1} depends on {2}.
{3}
{4}"' format: {
			  (self quoted: order victim name).
			  change title.
			  self class secondLine.
			  (self quoted: change description) }
]

{ #category : 'writing' }
TOCauseSnippet >> writeOn: aStream [
	"The blocks are the methods that made the change in my runs. The last line of the running code answers a text."

	| writer |
	writer := TOScriptWriter on: TOChangeScript.
	aStream << self comment withUnixLineEndings; lf.
	writer writeBlocksFor: {
			change selector.
			#recordOf: } on: aStream.
	deprecationsAsErrors ifTrue: [ aStream << self deprecationsCode withUnixLineEndings; lf ].
	aStream
		<< (writer variableFor: change selector);
		<< ' value: (';
		<< (writer variableFor: #recordOf:);
		<< ' value: #(';
		<< ((' ' join: (({ 'change' } , change fields) collect: [ :each | each asString printString ])));
		<< ')) value: [';
		lf.
	self writeRunOn: aStream.
	aStream << ' ]'; lf
]
