"
I answer verdicts from a rule instead of from images, so a test can try many searches at once.

	TOModelOracle rule: [ :names | (names includes: 'A>>#testBad') ifTrue: [ #sameFailure ] ifFalse: [ #passes ] ]

The block gets the names of the tests before the victim, in their order, and answers the kind of a verdict.
"
Class {
	#name : 'TOModelOracle',
	#superclass : 'TOOracle',
	#instVars : [
		'ruleBlock'
	],
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'instance creation' }
TOModelOracle class >> rule: aBlock [

	^ self new
		  rule: aBlock;
		  yourself
]

{ #category : 'running' }
TOModelOracle >> doesReproduce: aSnippet [

	^ true
]

{ #category : 'running' }
TOModelOracle >> judge: orders do: aBlock while: aCondition [

	orders withIndexDo: [ :each :index |
			aCondition value ifFalse: [ ^ self ].
			count := count + 1.
			aBlock value: index value: (self verdictOn: (each testsBeforeVictim collect: [ :test | test name ] as: Array)) ]
]

{ #category : 'accessing' }
TOModelOracle >> rule: aBlock [

	ruleBlock := aBlock
]

{ #category : 'private' }
TOModelOracle >> verdictOn: names [

	| kind |
	kind := ruleBlock value: names.
	kind = #passes ifTrue: [ ^ TOVerdict passes ].
	kind = #broke ifTrue: [ ^ TOVerdict broke: 'the model broke' ].
	^ TOVerdict
		  of: (TOResult
				   outcome: 'failed'
				   exceptionName: (kind = #sameFailure
						    ifTrue: [ 'TestFailure' ]
						    ifFalse: [ 'Error' ])
				   assertion: 'the assertion'
				   messageText: 'the text')
		  expecting: expected
]
