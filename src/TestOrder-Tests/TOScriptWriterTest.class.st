"
I test that TOImageScript can be written as a script, which an image without TestOrder can run.
"
Class {
	#name : 'TOScriptWriterTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'tests' }
TOScriptWriterTest >> testBrokenRules [

	| rules |
	rules := (TOScriptWriter on: TOBrokenScript) brokenRules.
	self
		assertCollection: rules
		hasSameElements: #( 'The class has instance variables' '#answersEarly: answers before its last statement'
			   '#givesItself uses self for something else than a message' '#sendsACascade sends a cascade to self'
			   '#sendsToSuper uses super' '#sendsWhatIsNotHere sends hash to self, which the class has not'
			   '#takes:five:arguments:or:more: has more than four arguments' )
]

{ #category : 'tests' }
TOScriptWriterTest >> testScriptDoesWhatTheMethodDoes [
	"The script ends with a period and a line end."

	| text source |
	text := String tab join: #( 'a' '100%' 'b' ).
	source := (TOScriptWriter on: TOImageScript) sourceSending: #encode: arguments: { text }.
	self assert: (Smalltalk compiler evaluate: (source allButLast: 2)) equals: (TOImageScript new encode: text)
]

{ #category : 'tests' }
TOScriptWriterTest >> testScriptHasOnlyWhatIsNeeded [

	| source |
	source := (TOScriptWriter on: TOImageScript) sourceSending: #write:on: arguments: #( 1 2 ).
	self assert: (source includesSubstring: 'encodeBlock := [').
	self deny: (source includesSubstring: 'decodeBlock')
]

{ #category : 'tests' }
TOScriptWriterTest >> testScriptOfTheImageKeepsTheRules [

	self assertEmpty: (TOScriptWriter on: TOImageScript) brokenRules
]

{ #category : 'tests' }
TOScriptWriterTest >> testScriptOfWrappedMethods [
	"A coverage tool puts its own objects in the place of the methods. The writer once wrote each of them again and again."

	| writer write |
	writer := TOScriptWriter on: TOImageScript.
	write := [ writer sourceSending: #runPlan:log: arguments: #( 'plan.txt' 'log.txt' ) ].
	self assert: (TOWrappedMethod in: TOImageScript during: write) equals: write value
]
