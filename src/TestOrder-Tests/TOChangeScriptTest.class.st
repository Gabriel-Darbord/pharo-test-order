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
TOChangeScriptTest >> testStepsOfAChange [

	| script |
	script := TOChangeScript new.
	self assert: (script isStep: 3 in: 'all').
	self assert: (script isStep: 3 in: '1 3').
	self deny: (script isStep: 3 in: '13')
]
