"
I write a run as text and read it back. Each line is a word and its fields, separated by tabs:

	test-order-run	1
	origin	recorded in this image
	image	Pharo-13.1.0+SNAPSHOT...
	vm	...
	option	deprecations-as-errors
	suite	Collections-Tests	42
	resource	MyResource
	test	SetTest	SetTest	testAdd	1	testAdd	passed	3
	build	2
	test	SetTest	SetTest	testBad	1	testBad	failed	5	TestFailure	SetTest>>#testBad: self assert: false	Assertion failed

When the run stopped before its end, a line `interrupted` comes after `vm` and says why. A `suite` has its name and its seed, if there is one. A `test` belongs to the suite above it, and has the class that builds it, its class, its selector, its place among the tests of that class and selector, its name in a report, its outcome and its time in milliseconds. A failure adds the class of the exception, the statement of the test that raised it, and its text. The outcome is empty when it is not known. A line `build` belongs to the test above it, and is there only when this test does not come from the first suite that its class built: see TOTest.

Inside a field, a percent sign, a tab and a line end are written %25, %09, %0A and %0D.

	String streamContents: [ :stream | (TORunFormat on: stream) write: aRun ]

"
Class {
	#name : 'TORunFormat',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'TestOrder-Orders',
	#package : 'TestOrder',
	#tag : 'Orders'
}

{ #category : 'accessing' }
TORunFormat class >> firstLine [
	"The name of the format and its version."

	^ String tab join: #( 'test-order-run' '1' )
]

{ #category : 'instance creation' }
TORunFormat class >> on: aStream [

	^ self new
		  stream: aStream;
		  yourself
]

{ #category : 'reading' }
TORunFormat >> nextFields [

	^ (stream nextLine splitOn: Character tab) collect: [ :each | TOImageScript new decode: each ] as: Array
]

{ #category : 'reading' }
TORunFormat >> read [

	| run suites |
	self readHeader.
	run := TORun new.
	suites := OrderedCollection new.
	[ stream atEnd ] whileFalse: [ self readLineInto: run suites: suites ].
	^ run
		  order: (TOOrder suites: (suites collect: [ :each |
								    (TOSuite named: each first tests: each third resources: each fourth)
									    seed: each second;
									    yourself ]));
		  yourself
]

{ #category : 'reading' }
TORunFormat >> readHeader [

	stream nextLine = self class firstLine ifFalse: [
		TOError signal: 'This is no run written by TestOrder: its first line is not "test-order-run 1"' ]
]

{ #category : 'reading' }
TORunFormat >> readLineInto: aRun suites: suites [

	| fields word |
	fields := self nextFields.
	word := fields first.
	word = 'origin' ifTrue: [ aRun origin: fields second ].
	word = 'image' ifTrue: [ aRun imageVersion: fields second ].
	word = 'vm' ifTrue: [ aRun vmVersion: fields second ].
	word = 'interrupted' ifTrue: [ aRun interruption: fields second ].
	word = 'option' ifTrue: [ aRun deprecationsAsErrors: true ].
	word = 'suite' ifTrue: [
			suites add: {
					fields second.
					(fields size > 2 ifTrue: [ fields third asInteger ]).
					OrderedCollection new.
					OrderedCollection new } ].
	word = 'resource' ifTrue: [ suites last fourth add: fields second ].
	word = 'test' ifTrue: [ suites last third add: (self testFrom: fields in: aRun) ].
	word = 'build' ifTrue: [ suites last third last build: fields second asInteger ]
]

{ #category : 'reading' }
TORunFormat >> resultFrom: fields [

	^ (fields size > 2
		   ifTrue: [
				   TOResult
					   outcome: fields first
					   exceptionName: fields third
					   assertion: fields fourth
					   messageText: fields fifth ]
		   ifFalse: [ TOResult outcome: fields first ])
		  milliseconds: fields second asInteger;
		  yourself
]

{ #category : 'accessing' }
TORunFormat >> stream: aStream [

	stream := aStream
]

{ #category : 'reading' }
TORunFormat >> testFrom: fields in: aRun [

	| test |
	test := TOTest
		        builderName: fields second
		        className: fields third
		        selector: fields fourth
		        index: fields fifth asInteger
		        label: fields sixth.
	(fields at: 7) ifNotEmpty: [ aRun resultOf: test put: (self resultFrom: (fields allButFirst: 6)) ].
	^ test
]

{ #category : 'writing' }
TORunFormat >> write: aRun [

	stream
		<< self class firstLine;
		lf.
	self write: 'origin' text: aRun origin.
	self write: 'image' text: aRun imageVersion.
	self write: 'vm' text: aRun vmVersion.
	self write: 'interrupted' text: aRun interruption.
	aRun deprecationsAsErrors ifTrue: [ self writeLine: #( 'option' 'deprecations-as-errors' ) ].
	aRun order suites do: [ :suite |
			self writeLine: {
					'suite'.
					suite name } , (suite seed ifNil: [ #(  ) ] ifNotNil: [ :seed | { seed } ]).
			suite resources do: [ :each |
					self writeLine: {
							'resource'.
							each } ].
			suite tests do: [ :each | self writeTest: each result: (aRun resultOf: each) ] ]
]

{ #category : 'writing' }
TORunFormat >> write: aWord text: aString [
	"What is not known has no line."

	aString ifNotEmpty: [
			self writeLine: {
					aWord.
					aString } ]
]

{ #category : 'writing' }
TORunFormat >> writeLine: fields [

	TOImageScript new write: fields on: stream
]

{ #category : 'writing' }
TORunFormat >> writeTest: aTest result: aResult [

	| fields |
	fields := {
		          'test'.
		          aTest builderName.
		          aTest className.
		          aTest selector.
		          aTest index.
		          aTest label } , (aResult ifNil: [ #( '' '' ) ] ifNotNil: [
			           {
				           aResult outcome.
				           aResult milliseconds } ]).
	self writeLine: ((aResult isNotNil and: [ aResult exceptionName isNotEmpty ])
			 ifTrue: [
					 fields , {
						 aResult exceptionName.
						 aResult assertion.
						 aResult messageText } ]
			 ifFalse: [ fields ]).
	aTest build = 1 ifFalse: [
			self writeLine: {
					'build'.
					aTest build } ]
]
