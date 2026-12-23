"
I am a planted case: a victim that has the same assertion twice, and fails at another one of them after a test.

- Victim: testChecksTwice, which fails alone at its first assertion
- testLeavesMark sets the class variable Mark. After it, the victim fails at its second assertion, which has the same text.
- So the victim fails in two different ways, and no list of my tests makes it pass. The right answer is a list with testLeavesMark that is not confirmed.

My victim fails, and must: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedTwiceTest',
	#superclass : 'TestCase',
	#classVars : [
		'Mark'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedTwiceTest >> testChecksTwice [

	| right |
	right := Mark isNotNil.
	self assert: right.
	right := Mark isNil.
	self assert: right
]

{ #category : 'tests' }
TOPlantedTwiceTest >> testLeavesMark [

	Mark := 'left by a test'.
	self assert: Mark isNotNil
]
