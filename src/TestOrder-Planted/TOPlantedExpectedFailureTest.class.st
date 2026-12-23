"
I am a planted case: a victim that my class expects to fail, and that passes after another test. For SUnit this is a failure, an unexpected pass.

- Victim: testNeedsAMark, which is in the expected failures of my class
- Culprit: testLeavesMark, which leaves a text in the class variable Mark

My victim passes in some orders, and must: I show what TestOrder finds. Do not repair me.

"
Class {
	#name : 'TOPlantedExpectedFailureTest',
	#superclass : 'TestCase',
	#classVars : [
		'Mark'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'testing' }
TOPlantedExpectedFailureTest >> expectedFailures [

	^ #( #testNeedsAMark )
]

{ #category : 'tests' }
TOPlantedExpectedFailureTest >> testLeavesMark [

	Mark := 'left by a test'.
	self assert: Mark isNotNil
]

{ #category : 'tests' }
TOPlantedExpectedFailureTest >> testNeedsAMark [

	self assert: Mark isNotNil
]
