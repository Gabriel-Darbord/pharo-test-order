"
I test what TOOracle remembers, and which order it answers when several run at once.
"
Class {
	#name : 'TOOracleTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TOOracleTest >> order [

	^ self orderOf: { ('S' -> #( 'A>>#testOne' 'A>>#testTwo' 'A>>#testVictim' )) }
]

{ #category : 'tests' }
TOOracleTest >> testFirstOfAnswersTheFirstInTheListAndNotTheFirstToEnd [

	| oracle order orders |
	order := self order.
	orders := {
		          order.
		          (order without: { order tests first }).
		          (order without: { order tests second }) }.
	oracle := TOBackwardOracle rule: [ :names |
			          (names includes: 'A>>#testTwo')
				          ifTrue: [ #passes ]
				          ifFalse: [ #sameFailure ] ].
	self assert: (oracle firstOf: orders suchThat: [ :each | each isReproduction ]) equals: 3.
	self assert: (oracle firstOf: orders suchThat: [ :each | each isPass ]) equals: 1.
	self assert: (oracle firstOf: orders suchThat: [ :each | each isBroken ]) equals: 0
]

{ #category : 'tests' }
TOOracleTest >> testForgetsWhenAnotherFailureIsExpected [

	| oracle order |
	order := self order.
	oracle := TOModelOracle rule: [ :names | #sameFailure ].
	oracle verdictOf: order.
	oracle expected: (TOResult
			 outcome: 'error'
			 exceptionName: 'ZeroDivide'
			 assertion: 'x'
			 messageText: '').
	self assert: (oracle verdictOf: order) isOtherFailure
]

{ #category : 'tests' }
TOOracleTest >> testRemembersAnOrder [

	| oracle order |
	oracle := TOModelOracle rule: [ :names | #sameFailure ].
	order := self order.
	2 timesRepeat: [ self assert: (oracle verdictOf: order) isReproduction ].
	2 timesRepeat: [ self assert: (oracle firstOf: { order } suchThat: [ :each | each isReproduction ]) equals: 1 ].
	self assert: oracle count equals: 1
]

{ #category : 'tests' }
TOOracleTest >> testRepeatedRunsAlwaysRun [

	| oracle |
	oracle := TOModelOracle rule: [ :names | #passes ].
	oracle verdictsOf: self order times: 3.
	oracle verdictsOf: self order times: 3.
	self assert: oracle count equals: 6
]
