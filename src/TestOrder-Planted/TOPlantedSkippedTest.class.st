"
I am a planted case: a culprit that does its damage and then skips.

- Victim: testNeedsNoMark
- Culprit: testLeavesMarkAndSkips, which sets the class variable Mark and then sends `skip`
- The other test changes nothing.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.

"
Class {
	#name : 'TOPlantedSkippedTest',
	#superclass : 'TestCase',
	#classVars : [
		'Mark'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedSkippedTest >> testAddsNumbers [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedSkippedTest >> testLeavesMarkAndSkips [

	Mark := 'left by a test'.
	self skip
]

{ #category : 'tests' }
TOPlantedSkippedTest >> testNeedsNoMark [

	self assert: Mark isNil
]
