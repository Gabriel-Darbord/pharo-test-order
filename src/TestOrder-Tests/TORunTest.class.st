"
I test TORun, and that TORunFormat reads back what it writes.
"
Class {
	#name : 'TORunTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TORunTest >> sampleRun [

	| run order |
	order := TOOrder suites: {
			         ((TOSuite
				           named: 'One-Tests'
				           tests: {
						           (TOTest named: 'A>>#testOne').
						           (TOTest
							            builderName: 'B'
							            className: 'P'
							            selector: 'testIt'
							            index: 2
							            label: 'testIt(#text->''a	b'')') }
				           resources: #( 'AResource' ))
				          seed: 42;
				          yourself).
			         (TOSuite named: 'Two-Tests' tests: { (TOTest named: 'A>>#testVictim') }) }.
	run := TORun order: order.
	run
		imageVersion: 'Pharo-15';
		vmVersion: 'v12';
		origin: '100% made up';
		deprecationsAsErrors: true.
	run resultOf: order tests first put: (TOResult outcome: 'passed').
	run resultOf: order victim put: (TOResult
			 outcome: 'failed'
			 exceptionName: 'TestFailure'
			 assertion: 'A>>#testVictim: self assert: false'
			 messageText: self twoLines).
	^ run
]

{ #category : 'tests' }
TORunTest >> testAnotherFileIsNoRun [

	self should: [ (TORunFormat on: 'Hello' readStream) read ] raise: TOError
]

{ #category : 'tests' }
TORunTest >> testBytesThatAreNoText [

	| file |
	file := FileSystem memory / 'bytes.run'.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: #[ 200 1 255 10 200 ] ].
	self
		should: [ TORun readFrom: file ]
		raise: TOError
		whoseDescriptionIncludes: 'no run written by TestOrder'
		description: 'It is no text'
]

{ #category : 'tests' }
TORunTest >> testFailures [

	self assert: (self namesOf: self sampleRun failures) equals: #( 'A>>#testVictim' )
]

{ #category : 'tests' }
TORunTest >> testFileOnTheDisk [
	"The second time, the file is there already."

	| file |
	file := FileSystem memory / 'failing.run'.
	2 timesRepeat: [ self sampleRun writeTo: file ].
	self assert: (TORun readFrom: file) order size equals: 3
]

{ #category : 'tests' }
TORunTest >> testInstances [
	"Only the test that is not of the first instance has a line for it."

	| run copy first |
	first := TOTest named: 'A>>#testOne'.
	run := TORun order: (TOOrder suites: { (TOSuite named: 'One' tests: {
					         first.
					         (first builtAfter: { first }) }) }).
	self assert: ((self textOf: run) lines count: [ :each | each beginsWith: 'build' ]) equals: 1.
	copy := (TORunFormat on: (self textOf: run) readStream) read.
	self assert: (copy order hasSameTestsAs: run order).
	self assert: (copy order tests collect: [ :each | each build ] as: Array) equals: #( 1 2 ).
	self assert: (copy testNamed: 'A>>testOne (instance 2)') identicalTo: copy order victim
]

{ #category : 'tests' }
TORunTest >> testInterruptedRun [

	| run copy |
	run := self sampleRun.
	self deny: run isInterrupted.
	self deny: ((self textOf: run) includesSubstring: 'interrupted').
	run interruption: 'the time was over'.
	copy := (TORunFormat on: (self textOf: run) readStream) read.
	self assert: copy isInterrupted.
	self assert: copy interruption equals: 'the time was over'
]

{ #category : 'tests' }
TORunTest >> testLinesThatCannotBeRead [
	"The user reads which line is wrong and why, and no line is left out without a word. In my table, a space is a tab and | ends a line."

	#( 'suite S|test Foo' '3: a line "test" has 7 or 10 fields after this word, and this one has 1'
	   'test A A testOne 1 testOne passed 3' '2: there is no line "suite" before it' 'resource R' '2: there is no line "suite" before it'
	   'suite S|build 2' '3: there is no line "test" before it' 'suite S|test A A testOne one testOne passed 3'
	   '3: "one" is not a number' 'suite S|test A A testOne 1 testOne passed soon' '3: "soon" is not a number'
	   'suite S soon' '2: "soon" is not a number' 'suite S|tset A A testOne 1 testOne passed 3'
	   '3: "tset" is no word that begins a line' 'option warnings' '2: "warnings" is no option of a run' ) pairsDo: [ :lines :reason |
			| text |
			text := String lf join: { TORunFormat firstLine } , ($| split: (lines copyReplaceAll: ' ' with: String tab)).
			self
				should: [ (TORunFormat on: text readStream) read ]
				raise: TOError
				whoseDescriptionIncludes: ('Line {1}' format: { (reason copyReplaceAll: ': ' with: ' of the run cannot be read: ') })
				description: lines ]
]

{ #category : 'tests' }
TORunTest >> testMissingFile [

	self should: [ TORun readFrom: FileSystem memory / 'nothing.run' ] raise: TOError
]

{ #category : 'tests' }
TORunTest >> testReadsWhatItWrites [

	| run copy |
	run := self sampleRun.
	copy := (TORunFormat on: (self textOf: run) readStream) read.
	self assert: (copy order hasSameTestsAs: run order).
	self assert: (self namesOf: copy order tests) equals: (self namesOf: run order tests).
	self assert: copy imageVersion equals: 'Pharo-15'.
	self assert: copy vmVersion equals: 'v12'.
	self assert: copy origin equals: '100% made up'.
	self assert: copy deprecationsAsErrors.
	self assert: copy order suites first seed equals: 42.
	self assert: copy order suites first resources equals: #( 'AResource' ).
	self assert: copy order suites second seed isNil.
	self assert: (copy resultOf: copy order victim) messageText equals: self twoLines.
	self assert: (copy resultOf: copy order tests second) isNil.
	self assert: (self textOf: copy) equals: (self textOf: run)
]

{ #category : 'tests' }
TORunTest >> testTestNamedPrefersTheExactName [
	"The other test failed, and its name differs only by a #."

	| run |
	run := TORun order: (self orderOf: { ('S' -> #( 'A>>#testOne(#a->#(#b))' 'A>>#testOne(#a->#(b))' )) }).
	run resultOf: run order tests second put: self failure.
	self assert: (run testNamed: 'A>>#testOne(#a->#(#b))') identicalTo: run order tests first.
	self assert: (run testNamed: 'A>>testOne(a->(b))') identicalTo: run order tests second
]

{ #category : 'tests' }
TORunTest >> testTestNamedPrefersTheOneThatFailed [

	| run |
	run := TORun order: (self orderOf: { ('S' -> #( 'A>>#testOne' 'A>>#testOne' 'A>>#testOne' )) }).
	run resultOf: run order tests second put: self failure.
	self assert: (run testNamed: 'A>>testOne') identicalTo: run order tests second.
	self should: [ run testNamed: 'A>>testTwo' ] raise: TOError
]

{ #category : 'private' }
TORunTest >> textOf: aRun [

	^ String streamContents: [ :stream | (TORunFormat on: stream) write: aRun ]
]

{ #category : 'private' }
TORunTest >> twoLines [

	^ 'Got
nothing' withUnixLineEndings
]
