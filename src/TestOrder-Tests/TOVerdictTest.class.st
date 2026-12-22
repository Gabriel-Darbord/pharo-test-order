"
I test TOVerdict and TOTally: which failures are the same one, and how verdicts are counted.
"
Class {
	#name : 'TOVerdictTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'tests' }
TOVerdictTest >> testAReportWithoutTheAssertion [
	"A JUnit report tells the exception only, so only this is compared."

	| reported |
	reported := TOResult
		            outcome: 'failed'
		            exceptionName: 'TestFailure'
		            assertion: ''
		            messageText: ''.
	self assert: (TOVerdict of: self failure expecting: reported) isReproduction
]

{ #category : 'tests' }
TOVerdictTest >> testAnotherAssertionIsAnotherFailure [

	| result verdict |
	result := TOResult
		          outcome: 'failed'
		          exceptionName: 'TestFailure'
		          assertion: 'A>>#testVictim: self assert: true'
		          messageText: 'Assertion failed'.
	verdict := TOVerdict of: result expecting: self failure.
	self deny: verdict isReproduction.
	self assert: verdict isOtherFailure
]

{ #category : 'tests' }
TOVerdictTest >> testAnotherExceptionIsAnotherFailure [

	| result |
	result := TOResult
		          outcome: 'error'
		          exceptionName: 'ZeroDivide'
		          assertion: 'A>>#testVictim: self assert: false'
		          messageText: ''.
	self assert: (TOVerdict of: result expecting: self failure) isOtherFailure
]

{ #category : 'tests' }
TOVerdictTest >> testBrokenRunIsNeitherPassNorFailure [

	| verdict |
	verdict := TOVerdict broke: 'it took too long'.
	self assert: verdict isBroken.
	self deny: verdict isPass.
	self deny: verdict isReproduction.
	self deny: verdict isOtherFailure.
	self assert: (verdict expecting: self failure) isBroken
]

{ #category : 'tests' }
TOVerdictTest >> testSameFailure [
	"The text is another one, as when it holds a time."

	| result |
	result := TOResult
		          outcome: 'failed'
		          exceptionName: 'TestFailure'
		          assertion: 'A>>#testVictim: self assert: false'
		          messageText: 'At 12:00'.
	self assert: (TOVerdict of: result expecting: self failure) isReproduction
]

{ #category : 'tests' }
TOVerdictTest >> testSkippedVictimPasses [

	self assert: (TOVerdict of: (TOResult outcome: 'skipped') expecting: self failure) isPass
]

{ #category : 'tests' }
TOVerdictTest >> testTallyCounts [

	| tally |
	tally := TOTally of: (self orderOf: { ('S' -> #( 'A>>#testVictim' )) }) verdicts: {
			         (TOVerdict failsWith: self failure).
			         TOVerdict passes.
			         (TOVerdict failsWith: self failure) }.
	self assert: tally printString equals: 'failed in the same way 2 of 3 times, passed 1 of 3 times'.
	self deny: tally isStable.
	self deny: tally isAlwaysReproduction.
	self deny: tally isNeverReproduction
]
