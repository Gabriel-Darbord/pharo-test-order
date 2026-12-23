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
		'stream',
		'lineNumber'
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
TORunFormat >> check: suites isAfter: aWord [

	suites ifEmpty: [ self signalWrongLine: ('there is no line "{1}" before it' format: { aWord }) ]
]

{ #category : 'reading' }
TORunFormat >> check: fields size: numbers [
	"Each kind of line has a number of fields, or one of two."

	(numbers includes: fields size) ifFalse: [
			self signalWrongLine: ('a line "{1}" has {2} fields after this word, and this one has {3}' format: {
						 fields first.
						 (' or ' join: (numbers collect: [ :each | (each - 1) asString ])).
						 (fields size - 1) }) ]
]

{ #category : 'reading' }
TORunFormat >> nextFields [

	lineNumber := lineNumber + 1.
	^ (stream nextLine splitOn: Character tab) collect: [ :each | TOImageScript new decode: each ] as: Array
]

{ #category : 'reading' }
TORunFormat >> numberFrom: aString [

	(aString isNotEmpty and: [ aString allSatisfy: [ :each | each isDigit ] ]) ifFalse: [
		self signalWrongLine: ('"{1}" is not a number' format: { aString }) ].
	^ aString asInteger
]

{ #category : 'reading' }
TORunFormat >> read [
	"A file can hold anything, also bytes that are no text."

	^ [ self readRun ]
		  on: ZnCharacterEncodingError
		  do: [ :error | error return: self signalNoRun ]
]

{ #category : 'reading' }
TORunFormat >> readHeader [

	lineNumber := 1.
	stream nextLine = self class firstLine ifFalse: [ self signalNoRun ]
]

{ #category : 'reading' }
TORunFormat >> readLineInto: aRun suites: suites [
	"A line that I do not know can be a test with a mistake in its first word. To leave it out would change the order."

	| fields word |
	fields := self nextFields.
	word := fields first.
	fields = #( '' ) ifTrue: [ ^ self ].
	(self readers at: word ifAbsent: [ self signalWrongLine: ('"{1}" is no word that begins a line' format: { word }) ])
		value: fields
		value: aRun
		value: suites
]

{ #category : 'reading' }
TORunFormat >> readOption: aString into: aRun [

	aString = 'deprecations-as-errors' ifFalse: [ self signalWrongLine: ('"{1}" is no option of a run' format: { aString }) ].
	aRun deprecationsAsErrors: true
]

{ #category : 'reading' }
TORunFormat >> readRun [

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
TORunFormat >> readers [
	"Answer what to do with the fields of each kind of line."

	^ Dictionary new
		  at: 'origin' put: [ :fields :run :suites | run origin: (self textIn: fields) ];
		  at: 'image' put: [ :fields :run :suites | run imageVersion: (self textIn: fields) ];
		  at: 'vm' put: [ :fields :run :suites | run vmVersion: (self textIn: fields) ];
		  at: 'interrupted' put: [ :fields :run :suites | run interruption: (self textIn: fields) ];
		  at: 'option' put: [ :fields :run :suites | self readOption: (self textIn: fields) into: run ];
		  at: 'suite' put: [ :fields :run :suites | suites add: (self suiteFrom: fields) ];
		  at: 'resource' put: [ :fields :run :suites |
				  self check: suites isAfter: 'suite'.
				  suites last fourth add: (self textIn: fields) ];
		  at: 'test' put: [ :fields :run :suites |
				  self check: suites isAfter: 'suite'.
				  suites last third add: (self testFrom: fields in: run) ];
		  at: 'build' put: [ :fields :run :suites |
				  self check: suites isAfter: 'suite'.
				  self check: suites last third isAfter: 'test'.
				  suites last third last build: (self numberFrom: (self textIn: fields)) ];
		  yourself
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
		  milliseconds: (self numberFrom: fields second);
		  yourself
]

{ #category : 'reading' }
TORunFormat >> signalNoRun [

	TOError signal: 'This is no run written by TestOrder: its first line is not "test-order-run 1"'
]

{ #category : 'reading' }
TORunFormat >> signalWrongLine: aString [

	TOError signal: ('Line {1} of the run cannot be read: {2}' format: {
				 lineNumber.
				 aString })
]

{ #category : 'accessing' }
TORunFormat >> stream: aStream [

	stream := aStream
]

{ #category : 'reading' }
TORunFormat >> suiteFrom: fields [
	"The name, the seed, the tests and the resources."

	self check: fields size: #( 2 3 ).
	^ {
		  fields second.
		  (fields size > 2 ifTrue: [ self numberFrom: fields third ]).
		  OrderedCollection new.
		  OrderedCollection new }
]

{ #category : 'reading' }
TORunFormat >> testFrom: fields in: aRun [

	| test |
	self check: fields size: #( 8 11 ).
	test := TOTest
		        builderName: fields second
		        className: fields third
		        selector: fields fourth
		        index: (self numberFrom: fields fifth)
		        label: fields sixth.
	(fields at: 7) ifNotEmpty: [ aRun resultOf: test put: (self resultFrom: (fields allButFirst: 6)) ].
	^ test
]

{ #category : 'reading' }
TORunFormat >> textIn: fields [

	self check: fields size: #( 2 ).
	^ fields second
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
