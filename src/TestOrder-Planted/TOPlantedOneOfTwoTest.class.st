"
I am a planted case: a victim with two culprits, of which one is enough.

- Victim: testNeedsNoGlobal
- Culprit: testLeavesGlobal or testLeavesGlobalToo, which both add the global TOPlantedGlobal. The right answer has one of them, not both.
- The other tests change nothing.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedOneOfTwoTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedOneOfTwoTest >> testAddsNumbers [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedOneOfTwoTest >> testJoinsStrings [

	self assert: 'ab' , 'c' equals: 'abc'
]

{ #category : 'tests' }
TOPlantedOneOfTwoTest >> testLeavesGlobal [

	self class environment at: #TOPlantedGlobal put: 1
]

{ #category : 'tests' }
TOPlantedOneOfTwoTest >> testLeavesGlobalToo [

	self class environment at: #TOPlantedGlobal put: 2
]

{ #category : 'tests' }
TOPlantedOneOfTwoTest >> testNeedsNoGlobal [

	self deny: (self class environment includesKey: #TOPlantedGlobal)
]
