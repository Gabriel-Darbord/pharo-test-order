"
My subclasses test the parts of TestOrder that need no other image. I make orders from the names of tests that do not exist:

	self orderOf: { 'Suite' -> #( 'A>>#testOne' 'B>>#testTwo' ) }
"
Class {
	#name : 'TOModelTestCase',
	#superclass : 'TestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'testing' }
TOModelTestCase class >> isAbstract [

	^ self == TOModelTestCase
]

{ #category : 'building' }
TOModelTestCase >> failure [

	^ TOResult
		  outcome: 'failed'
		  exceptionName: 'TestFailure'
		  assertion: 'A>>#testVictim: self assert: false'
		  messageText: 'Assertion failed'
]

{ #category : 'building' }
TOModelTestCase >> namesOf: tests [

	^ tests collect: [ :each | each name ] as: Array
]

{ #category : 'building' }
TOModelTestCase >> orderOf: suites [
	"Each suite is an association of a name and the names of its tests."

	^ TOOrder suites:
		  (suites collect: [ :each | TOSuite named: each key tests: (each value collect: [ :name | TOTest named: name ]) ])
]
