"
I write a piece of code that runs the tests of an order, one after the other, in an image that does not have TestOrder.

	(TOSnippet order: anInvestigation finalOrder) source

The earlier tests may fail, as in a normal run. The last test is not protected: when it fails, its failure opens a debugger, or ends the command line with an error. When it passes, the code answers `'passed'`.

The code runs the tests as the command line of Pharo does: it makes the resources of a suite available before the first test, all the tests of the suite share them, and they are reset after the suite. It does not use `TestSuite>>run`, which shuffles the tests.

A class can expect a test to fail, and then the failure to reproduce is that the test passes. With `expectsPass: true`, the code signals a TestFailure when the last test passes, and answers `'passed'` when it fails as its class expects.

The command `st` of Pharo ends a piece of code at each exclamation mark, also inside a comment. So a name in a comment has `%21` in its place.
"
Class {
	#name : 'TOSnippet',
	#superclass : 'Object',
	#instVars : [
		'order',
		'deprecationsAsErrors',
		'expectsPass'
	],
	#category : 'TestOrder-Use',
	#package : 'TestOrder',
	#tag : 'Use'
}

{ #category : 'instance creation' }
TOSnippet class >> order: anOrder [

	^ self new
		  order: anOrder;
		  yourself
]

{ #category : 'files' }
TOSnippet class >> outputAt: aFileReference [
	"Answer the file for a snippet. It replaces only the file of another snippet."

	^ TOOutputFile at: aFileReference line: 2 is: self secondLine
]

{ #category : 'files' }
TOSnippet class >> secondLine [
	"The end of the comment that begins with the name of the victim."

	^ 'TestOrder wrote this code. Run it once, in a fresh copy of the image. The last test is not protected: its failure is the one to look at."'
]

{ #category : 'writing' }
TOSnippet >> comment [

	^ '"{1} fails after the tests before it in this list.
{2}' format: {
			  (self quoted: order victim name).
			  self class secondLine }
]

{ #category : 'accessing' }
TOSnippet >> deprecationsAsErrors: aBoolean [

	deprecationsAsErrors := aBoolean
]

{ #category : 'writing' }
TOSnippet >> deprecationsCode [
	"Pharo 13 does not have these classes, and its command line does not treat deprecations as errors."

	^ '"The run treated deprecations as errors."
Smalltalk globals at: #NeverRewriteDeprecation ifPresent: [ :never |
	Deprecation reaction: (Smalltalk globals at: #ErrorAtEndOfCompatibilityPeriodDeprecationReaction); rewriting: never ].'
]

{ #category : 'accessing' }
TOSnippet >> expectsPass: aBoolean [
	"The class of the victim expects it to fail, and it passed."

	expectsPass := aBoolean
]

{ #category : 'initialization' }
TOSnippet >> initialize [

	super initialize.
	deprecationsAsErrors := false.
	expectsPass := false
]

{ #category : 'writing' }
TOSnippet >> lastTestCode [
	"The text of the failure is the one that TOImageScript>>outcomeOfSnippet:victim:failures: knows."

	^ expectsPass
		  ifFalse: [ 'each runCaseManaged' ]
		  ifTrue: [
				  '
						"The class of this test expects it to fail. So the failure to look at is that it passes."
						([ each runCaseManaged. true ] on: Error, TestFailure, Halt, TestSkipped do: [ :ended | ended return: false ])
							ifTrue: [ TestFailure signal: ''Unexpected pass: the class of this test expects it to fail'' ]' ]
]

{ #category : 'accessing' }
TOSnippet >> order [

	^ order
]

{ #category : 'accessing' }
TOSnippet >> order: anOrder [

	order := anOrder
]

{ #category : 'private' }
TOSnippet >> quoted: aString [
	"The text goes in a comment, on one line. For the command st, an exclamation mark ends a piece of code, also inside a comment, and two of them are one mark. For the compiler, two are two. So I write %21."

	^ ((' ' join: aString lines) copyReplaceAll: '"' with: '""') copyReplaceAll: '!' with: '%21'
]

{ #category : 'writing' }
TOSnippet >> runningCode [
	"Like TOImageScript, build the suite of a class once, and once more for each other instance, and make the resources ready before the first test. A test before the last one may end in each way that TOImageScript>>outcomeFor: knows."

	^ ') in: [ :suites |
	suites do: [ :suite |
		| built cases resources |
		built := Dictionary new.
		cases := suite collect: [ :row |
			((built at: { row first. row fifth } ifAbsentPut: [ (Smalltalk globals at: row first asSymbol) buildSuite tests ])
				select: [ :each | each class name = row second and: [ each selector = row third asSymbol ] ]) at: row fourth ].
		resources := (cases flatCollect: [ :each | each resources asArray ]) asOrderedCollection removeDuplicates.
		resources do: [ :each | each isAvailable ifFalse: [ each signalInitializationError ] ].
		[ CurrentExecutionEnvironment runTestsBy: [
			cases withIndexDo: [ :each :index |
				(suite == suites last and: [ index = cases size ])
					ifTrue: [ runLastTest ]
					ifFalse: [ [ each runCaseManaged ] on: Error, TestFailure, Halt, TestSkipped do: [ :ended | ended return ] ] ] ] ]
			ensure: [ resources do: [ :each | each reset ] ] ] ].
''passed''
' copyReplaceAll: 'runLastTest' with: self lastTestCode
]

{ #category : 'accessing' }
TOSnippet >> source [

	^ String streamContents: [ :stream | self writeOn: stream ]
]

{ #category : 'running' }
TOSnippet >> start: aCopy limit: seconds [
	"Run my code in this copy of the image, as it is. The log tells about its last test only."

	aCopy
		start: ((TOScriptWriter on: TOImageScript) sourceSending: #runSnippet:victim:log: arguments: {
					 'snippet.st'.
					 {
						 order size.
						 self victim className.
						 self victim selector asString }.
					 'log.txt' })
		files: { ('snippet.st' -> [ :stream | self writeOn: stream ]) }
		limit: seconds
]

{ #category : 'accessing' }
TOSnippet >> victim [

	^ order victim
]

{ #category : 'writing' }
TOSnippet >> writeOn: aStream [

	aStream
		<< self comment withUnixLineEndings;
		lf.
	deprecationsAsErrors ifTrue: [
			aStream
				<< self deprecationsCode withUnixLineEndings;
				lf ].
	self writeRunOn: aStream
]

{ #category : 'writing' }
TOSnippet >> writeRunOn: aStream [

	aStream
		<<
			'"Each row: the class that builds the test, the class of the test, its selector, its place among those with this selector, and which instance of it."';
		lf;
		<< '#(';
		lf.
	order suites do: [ :each | self writeSuite: each on: aStream ].
	aStream << self runningCode withUnixLineEndings
]

{ #category : 'writing' }
TOSnippet >> writeSuite: aSuite on: aStream [

	aStream
		tab;
		<< '#( "';
		<< (self quoted: aSuite name);
		<< '"';
		lf.
	aSuite tests do: [ :each |
			aStream
				tab;
				tab;
				<< '#( ';
				print: each builderName;
				space;
				print: each className;
				space;
				print: each selector asString;
				space;
				print: each index;
				space;
				print: each build;
				<< ' )';
				lf ].
	aStream
		tab;
		<< ')';
		lf
]
