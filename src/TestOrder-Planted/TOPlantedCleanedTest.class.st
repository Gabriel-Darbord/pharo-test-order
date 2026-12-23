"
I am a planted case: a victim whose resource cleans what the culprit leaves, but too early.

- Victim: testNeedsNoMark
- Culprit: TOPlantedMarkingTest>>#testLeavesMark, which leaves a text in my class variable Mark, and does not use the resource
- The victim uses TOPlantedCleaningResource, which removes the mark when it becomes available. The runner of Pharo makes the resources of a suite available before its first test, so the culprit runs after the cleaning, and the victim fails.
- A snippet that makes the resource available only when a test needs it lets the victim pass.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.

"
Class {
	#name : 'TOPlantedCleanedTest',
	#superclass : 'TestCase',
	#classVars : [
		'Mark'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'accessing' }
TOPlantedCleanedTest class >> mark [

	   ^ Mark
]

{ #category : 'accessing' }
TOPlantedCleanedTest class >> mark: aString [

	   Mark := aString
]

{ #category : 'accessing' }
TOPlantedCleanedTest class >> resources [

	^ { TOPlantedCleaningResource }
]

{ #category : 'tests' }
TOPlantedCleanedTest >> testNeedsNoMark [

	self assert: Mark isNil
]
