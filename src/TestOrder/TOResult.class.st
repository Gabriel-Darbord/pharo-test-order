"
I am what one test did in one run.

My `outcome` is one of `passed`, `failed`, `error`, `skipped`, `expected failure` and `unexpected pass`. When the test failed, I also know the class of the exception, the statement of the test that raised it (`assertion`) and the text of the exception.

Two failures are the same when the exception class and the assertion are the same. The text is not compared, because it often holds a time, a hash or a path.

	(TOResult outcome: 'failed' exceptionName: 'TestFailure' assertion: 'FooTest>>#testBar: self assert: x' messageText: 'Got nil instead of 1.')
		isSameFailureAs: aResult
"
Class {
	#name : 'TOResult',
	#superclass : 'Object',
	#instVars : [
		'outcome',
		'milliseconds',
		'exceptionName',
		'assertion',
		'messageText'
	],
	#category : 'TestOrder-Orders',
	#package : 'TestOrder',
	#tag : 'Orders'
}

{ #category : 'instance creation' }
TOResult class >> outcome: aString [

	^ self
		  outcome: aString
		  exceptionName: ''
		  assertion: ''
		  messageText: ''
]

{ #category : 'instance creation' }
TOResult class >> outcome: aString exceptionName: anExceptionName assertion: anAssertion messageText: aText [

	^ self new
		  setOutcome: aString
		  exceptionName: anExceptionName
		  assertion: anAssertion
		  messageText: aText
]

{ #category : 'accessing' }
TOResult >> assertion [

	^ assertion
]

{ #category : 'accessing' }
TOResult >> exceptionName [

	^ exceptionName
]

{ #category : 'testing' }
TOResult >> hasDetails [
	"A console or a report of a CI server says that a test failed, but not always how."

	^ exceptionName isNotEmpty and: [ assertion isNotEmpty ]
]

{ #category : 'private' }
TOResult >> is: aString sameAs: anotherString [

	^ aString isEmpty or: [ anotherString isEmpty or: [ aString = anotherString ] ]
]

{ #category : 'testing' }
TOResult >> isFailure [
	"A test that should fail and passes is a failure for SUnit too."

	^ #( 'failed' 'error' 'unexpected pass' ) includes: outcome
]

{ #category : 'testing' }
TOResult >> isSameFailureAs: aResult [
	"The report of a build tells the class of the exception but not the assertion, so what one of us does not know is not compared."

	^ self isFailure and: [
			  outcome = aResult outcome and: [
				  (self is: exceptionName sameAs: aResult exceptionName) and: [ self is: assertion sameAs: aResult assertion ] ] ]
]

{ #category : 'testing' }
TOResult >> isUnexpectedPass [

	^ outcome = 'unexpected pass'
]

{ #category : 'accessing' }
TOResult >> messageText [

	^ messageText
]

{ #category : 'accessing' }
TOResult >> milliseconds [

	^ milliseconds
]

{ #category : 'accessing' }
TOResult >> milliseconds: anInteger [

	milliseconds := anInteger
]

{ #category : 'accessing' }
TOResult >> outcome [

	^ outcome
]

{ #category : 'printing' }
TOResult >> printOn: aStream [

	aStream << outcome.
	exceptionName ifNotEmpty: [ aStream << ', ' << exceptionName ].
	assertion ifNotEmpty: [ aStream << ' at ' << assertion ].
	messageText ifNotEmpty: [ aStream << ': ' << messageText ]
]

{ #category : 'initialization' }
TOResult >> setOutcome: aString exceptionName: anExceptionName assertion: anAssertion messageText: aText [

	outcome := aString.
	exceptionName := anExceptionName.
	assertion := anAssertion.
	messageText := aText.
	milliseconds := 0
]
