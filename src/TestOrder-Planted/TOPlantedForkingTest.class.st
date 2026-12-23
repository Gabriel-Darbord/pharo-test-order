"
I am a planted case: a victim that fails in a process that it starts.

- Victim: testStartsAProcess. Its process signals an error when it finds a mark. The test itself comes to its end, and then SUnit signals TestFailedByForkedProcess.
- Culprit: testLeavesMark, which leaves a text in the class variable Mark
- A tool that looks for the failure only inside the method of the test does not see it.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.

"
Class {
	#name : 'TOPlantedForkingTest',
	#superclass : 'TestCase',
	#classVars : [
		'Mark'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedForkingTest >> testLeavesMark [

	Mark := 'left by a test'.
	self assert: Mark isNotNil
]

{ #category : 'tests' }
TOPlantedForkingTest >> testStartsAProcess [

	| ended |
	ended := Semaphore new.
	[ [ Mark ifNotNil: [ self error: 'There is a mark' ] ] ensure: [ ended signal ] ] fork.
	ended waitTimeoutSeconds: 5
]
