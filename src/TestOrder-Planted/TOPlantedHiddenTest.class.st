"
I am a planted case: a victim with one culprit, and a test that hides the failure.

- Victim: testNeedsNoMark
- Culprit: testLeavesMark, which sets the class variable Mark
- Hides the failure: testCleansMark, when it runs between the culprit and the victim
- The other tests change nothing.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedHiddenTest',
	#superclass : 'TestCase',
	#classVars : [
		'Mark'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedHiddenTest >> testAddsNumbers [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedHiddenTest >> testCleansMark [

	Mark := nil.
	self assert: Mark isNil
]

{ #category : 'tests' }
TOPlantedHiddenTest >> testJoinsStrings [

	self assert: 'ab' , 'c' equals: 'abc'
]

{ #category : 'tests' }
TOPlantedHiddenTest >> testLeavesMark [

	Mark := 'left by a test'.
	self assert: Mark isNotNil
]

{ #category : 'tests' }
TOPlantedHiddenTest >> testNeedsNoMark [

	self assert: Mark isNil
]
