"
My tests depend on the speed of the computer. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedPauseTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedPauseTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedPauseTest >> testDeep [

	self assert: (TOPlantedLibrary new answerWithin: 200) equals: 42
]

{ #category : 'tests' }
TOPlantedPauseTest >> testDeepTwin [

	self assert: (TOPlantedLibrary new answerWithin: 60000) equals: 42
]

{ #category : 'tests' }
TOPlantedPauseTest >> testNear [

	| isDone |
	isDone := false.
	[
		(Delay forMilliseconds: 60) wait.
		(Delay forMilliseconds: 60) wait.
		isDone := true ] forkAt: Processor userSchedulingPriority + 1.
	(Delay forMilliseconds: 250) wait.
	self assert: isDone
]

{ #category : 'tests' }
TOPlantedPauseTest >> testNearTwin [

	| isDone semaphore |
	isDone := false.
	semaphore := Semaphore new.
	[
		(Delay forMilliseconds: 60) wait.
		(Delay forMilliseconds: 60) wait.
		isDone := true.
		semaphore signal ] forkAt: Processor userSchedulingPriority + 1.
	semaphore wait.
	self assert: isDone
]
