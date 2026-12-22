"
I am a planted case: a victim with one culprit.

- Victim: testNeedsNoMark
- Culprit: testLeavesMark, which sets the class variable Mark
- The other tests change nothing.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedOneCulpritTest',
	#superclass : 'TestCase',
	#classVars : [
		'Mark'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedOneCulpritTest >> testAddsNumbers [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedOneCulpritTest >> testJoinsStrings [

	self assert: 'ab' , 'c' equals: 'abc'
]

{ #category : 'tests' }
TOPlantedOneCulpritTest >> testLeavesMark [

	Mark := 'left by a test'.
	self assert: Mark isNotNil
]

{ #category : 'tests' }
TOPlantedOneCulpritTest >> testNeedsNoMark [

	self assert: Mark isNil
]

{ #category : 'tests' }
TOPlantedOneCulpritTest >> testReversesArrays [

	self assert: #( 1 2 ) reversed equals: #( 2 1 )
]
