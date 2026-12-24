"
My tests depend on the end of a second. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedSecondTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedSecondTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedSecondTest >> testDeep [

	| library |
	library := TOPlantedLibrary new.
	self assert: library stampOfNewEntry equals: library stampOfNow
]

{ #category : 'tests' }
TOPlantedSecondTest >> testDeepTwin [

	| library now |
	library := TOPlantedLibrary new.
	now := DateAndTime now.
	self assert: (library stampOf: now) equals: (library stampOf: now)
]

{ #category : 'tests' }
TOPlantedSecondTest >> testNear [

	| before |
	before := DateAndTime now.
	self assert: DateAndTime now asSeconds equals: before asSeconds
]

{ #category : 'tests' }
TOPlantedSecondTest >> testNearTwin [

	| before |
	before := DateAndTime now.
	self assert: DateAndTime now >= before
]
