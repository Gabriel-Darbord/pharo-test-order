"
I am a planted case: a victim whose resource cleans what the culprit leaves, but too early.

- Victim: testNeedsNoMark
- Culprit: testLeavesMark, which leaves a text in the class variable Mark
- The victim uses TOPlantedCleaningResource, which removes the mark when it becomes available. SUnit makes the resources of a suite available before its first test, so the culprit runs after the cleaning, and the victim fails.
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

{ #category : 'cleaning' }
TOPlantedCleanedTest class >> cleanMark [

	Mark := nil
]

{ #category : 'accessing' }
TOPlantedCleanedTest class >> resources [

	^ { TOPlantedCleaningResource }
]

{ #category : 'tests' }
TOPlantedCleanedTest >> testLeavesMark [

	Mark := 'left by a test'.
	self assert: Mark isNotNil
]

{ #category : 'tests' }
TOPlantedCleanedTest >> testNeedsNoMark [

	self assert: Mark isNil
]
