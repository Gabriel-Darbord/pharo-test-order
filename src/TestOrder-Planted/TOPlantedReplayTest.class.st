"
I am a planted case: a victim that fails in a replay of TestOrder, and never in a snippet.

- Victim: testNeedsNoMarkInAReplay, which looks for the file that has the plan of a replay
- Culprit: testLeavesMark, which sets the class variable Mark
- So the list is right, and the snippet does not reproduce the failure. TestOrder must say so.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.

"
Class {
	#name : 'TOPlantedReplayTest',
	#superclass : 'TestCase',
	#classVars : [
		'Mark'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedReplayTest >> testLeavesMark [

	Mark := 'left by a test'.
	self assert: Mark isNotNil
]

{ #category : 'tests' }
TOPlantedReplayTest >> testNeedsNoMarkInAReplay [

	self assert: (Mark isNil or: [ 'plan.txt' asFileReference exists not ])
]
