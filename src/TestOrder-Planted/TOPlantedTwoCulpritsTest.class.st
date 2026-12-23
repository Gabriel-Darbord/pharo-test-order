"
I am a planted case: a victim with two culprits that are both needed.

- Victim: testNeedsOneSideAtMost
- Culprits: testLeavesLeft and testLeavesRight, which set two class-side variables
- The other tests change nothing.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedTwoCulpritsTest',
	#superclass : 'TestCase',
	#classInstVars : [
		'left',
		'right'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'accessing' }
TOPlantedTwoCulpritsTest class >> hasBothSides [

	^ left = true and: [ right = true ]
]

{ #category : 'accessing' }
TOPlantedTwoCulpritsTest class >> left: aBoolean [

	left := aBoolean
]

{ #category : 'accessing' }
TOPlantedTwoCulpritsTest class >> right: aBoolean [

	right := aBoolean
]

{ #category : 'tests' }
TOPlantedTwoCulpritsTest >> testAddsNumbers [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedTwoCulpritsTest >> testJoinsStrings [

	self assert: 'ab' , 'c' equals: 'abc'
]

{ #category : 'tests' }
TOPlantedTwoCulpritsTest >> testLeavesLeft [

	self class left: true
]

{ #category : 'tests' }
TOPlantedTwoCulpritsTest >> testLeavesRight [

	self class right: true
]

{ #category : 'tests' }
TOPlantedTwoCulpritsTest >> testNeedsOneSideAtMost [

	self deny: self class hasBothSides
]
