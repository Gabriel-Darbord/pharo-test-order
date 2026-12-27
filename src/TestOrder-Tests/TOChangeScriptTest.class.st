"
I test the parts of TOChangeScript that change nothing in the image that runs me. The changes themselves are tested in copies: see TOPlantedCausesTest.
"
Class {
	#name : 'TOChangeScriptTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'tests' }
TOChangeScriptTest >> testMethodsComeBack [
	"The very same methods are there again, also after an error."

	| script place before |
	script := TOChangeScript new.
	place := {
		         TOTest.
		         #name }.
	before := TOTest >> #name.
	self
		should: [
				script replace: { place } with: [ :call | 'another name' ] during: [
						self assert: (TOTest named: 'A>>#testOne') name equals: 'another name'.
						TOError signal: 'inside' ] ]
		raise: TOError.
	self assert: TOTest >> #name identicalTo: before.
	self assert: (TOTest named: 'A>>#testOne') name equals: 'A>>#testOne'
]

{ #category : 'tests' }
TOChangeScriptTest >> testMovedFileTimes [
	"The number of a file attribute decides whether it is a time."

	| script call |
	script := TOChangeScript new.
	call := [ :number |
		        {
			        File.
			        {
				        'a.txt'.
				        number }.
			        (File class >> #primFileAttribute:number:) } ].
	self assert: (script moved: 100 by: 5 for: (call value: 10)) equals: 105.
	self assert: (script moved: 100 by: 5 for: (call value: 8)) equals: 100.
	self
		assert: (script movedTimesIn: #( 'a.txt' 100 200 false 3 ) copy by: 5 for: #lookupDirectory:filename:)
		equals: #( 'a.txt' 105 205 false 3 ).
	self assert: (script movedTimesIn: nil by: 5 for: #lookupDirectory:filename:) equals: nil
]

{ #category : 'tests' }
TOChangeScriptTest >> testNodeBeforeAnOperator [

	| nodeIn |
	nodeIn := [ :text | (TOChangeScript new nodeBefore: (OCParser parseExpression: text)) sourceCode ].
	self assert: (nodeIn value: 'x + 4') equals: '4'.
	self assert: (nodeIn value: '3 + 4') equals: '3'.
	self assert: (nodeIn value: 'x == nil') equals: 'nil'.
	self assert: (nodeIn value: '3 + x') equals: '3 + x'.
	self assert: (nodeIn value: 'x max: 4') equals: 'x max: 4'
]

{ #category : 'tests' }
TOChangeScriptTest >> testRecordOfAChange [
	"A plan writes the fields as texts."

	| change record |
	change := TOSharedFileChange
		          value: 'remove'
		          source: 'time'
		          steps: '5'
		          names: #( 'a.zip' ).
	record := TOChangeScript new recordOf: { 'change' } , change fields.
	self assert: (record at: #kind) equals: 'file'.
	self assert: (record at: #value) equals: 'remove'.
	self assert: (record at: #source) equals: 'time'.
	self assert: (record at: #steps) equals: '5'.
	self assert: (record at: #names) equals: #( 'a.zip' )
]

{ #category : 'tests' }
TOChangeScriptTest >> testScriptKeepsTheRules [

	self assertEmpty: (TOScriptWriter on: TOChangeScript) brokenRules
]

{ #category : 'tests' }
TOChangeScriptTest >> testSeedIsNoStepOfTheClock [
	"A generator can take its seed from the clock. With a clock that is changed, it would give the same numbers each time."

	| script recordOf random |
	script := TOChangeScript new.
	recordOf := [ :source |
		            {
			            (#source -> source).
			            (#home -> nil).
			            (#others -> #(  )) } asDictionary ].
	random := Random seed: 1.
	self assertEmpty: (script
			 framesOfStepFrom: (Context
					  sender: thisContext
					  receiver: random
					  method: Random >> #next
					  arguments: #(  ))
			 in: (recordOf value: 'time')).
	self denyEmpty: (script
			 framesOfStepFrom: (Context
					  sender: thisContext
					  receiver: random
					  method: Random >> #next
					  arguments: #(  ))
			 in: (recordOf value: 'random')).
	self denyEmpty: (script framesOfStepFrom: thisContext in: (recordOf value: 'time'))
]

{ #category : 'tests' }
TOChangeScriptTest >> testSnippetOfEachKindCompiles [
	"Only the methods that a change needs are in its code. Inside a block, the code is compiled and does not run."

	TOChange kinds do: [ :kind |
			| snippet source change |
			change := kind
				          value: '2030 1 2 3 4 5'
				          source: 'time'
				          steps: '1'
				          names: #( 'a.txt' ).
			kind = TOCollectorChange ifTrue: [ change := change withValue: 'full' ].
			kind = TOSharedFileChange ifTrue: [ change := change withValue: 'write' ].
			snippet := TOCauseSnippet order: (self orderOf: { ('One' -> #( 'TOTestTest>>#testVictim' )) }).
			snippet change: change.
			source := snippet source.
			self assert: (source includesSubstring: TOCauseSnippet secondLine).
			self assert: (self class compiler evaluate: '[ ' , source , ' ]') isBlock.
			self deny: (source includesSubstring: 'runPlanBlock') ]
]

{ #category : 'tests' }
TOChangeScriptTest >> testStepInAResource [
	"A resource is made ready before the test. The methods below its own are those of SUnit and of the program that runs the tests, and tell nothing about it."

	| context |
	context := nil.
	{
		(TestSuite new -> (TestSuite >> #setUp)).
		(TOPlantedImage -> (TestResource class >> #makeAvailable)).
		(TOPlantedImage new -> (TOPlantedImage >> #setUp)).
		(TOPlantedImage new -> (TOPlantedImage >> #copyImage)) } do: [ :each |
			context := Context
				           sender: context
				           receiver: each key
				           method: each value
				           arguments: #(  ) ].
	self
		assert: ((TOChangeScript new framesOfStepFrom: context in: {
					  (#source -> 'time').
					  (#home -> nil).
					  (#others -> #(  )) } asDictionary) collect: [ :each | each first ])
		equals: {
				(TOPlantedImage >> #copyImage).
				(TOPlantedImage >> #setUp) }
]

{ #category : 'tests' }
TOChangeScriptTest >> testStepsOfAChange [

	| script |
	script := TOChangeScript new.
	self assert: (script isStep: 3 in: 'all').
	self assert: (script isStep: 3 in: '1 3').
	self deny: (script isStep: 3 in: '13')
]

{ #category : 'tests' }
TOChangeScriptTest >> testTimesOfALateFile [
	"Only a time that is the given second is one second earlier. The systems count from different years, so the place in the minute tells."

	| script call |
	script := TOChangeScript new.
	call := [ :selector :arguments |
		        {
			        File.
			        arguments.
			        (File class >> selector) } ].
	self assert: (script timesIn: 100 before: 40 for: (call value: #primFileAttribute:number: value: #( 'a.txt' 10 ))) equals: 99.
	self assert: (script timesIn: 100 before: 41 for: (call value: #primFileAttribute:number: value: #( 'a.txt' 10 ))) equals: 100.
	self assert: (script timesIn: 100 before: 40 for: (call value: #primFileAttribute:number: value: #( 'a.txt' 8 ))) equals: 100.
	self
		assert: (script
				 timesIn: #( 'a.txt' 100 160 false 3 ) copy
				 before: 40
				 for: (call value: #lookupDirectory:filename: value: #( '/tmp' 'a.txt' )))
		equals: #( 'a.txt' 99 159 false 3 )
]

{ #category : 'tests' }
TOChangeScriptTest >> testVariableThatIsHidden [
	"A test can still set it, and it has its first value again at the end."

	| script environment |
	script := TOChangeScript new.
	environment := OSEnvironment current.
	environment at: 'TESTORDER_HIDDEN' put: 'first'.
	[
		script change: (script recordOf: #( 'change' 'variable' 'TESTORDER_HIDDEN' 'environment' 'all' )) during: [
				self assert: (environment at: 'TESTORDER_HIDDEN' ifAbsent: [ 'nothing' ]) equals: 'nothing'.
				environment at: 'TESTORDER_HIDDEN' put: 'second'.
				self assert: (environment at: 'TESTORDER_HIDDEN') equals: 'second' ].
		self assert: (environment at: 'TESTORDER_HIDDEN') equals: 'first' ] ensure: [ environment removeKey: 'TESTORDER_HIDDEN' ]
]
