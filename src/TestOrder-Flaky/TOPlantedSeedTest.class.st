"
My tests depend on random numbers. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedSeedTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedSeedTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedSeedTest >> testDeep [

	self deny: (TOPlantedLibrary new shuffled: #( 1 2 3 4 5 )) last equals: 1
]

{ #category : 'tests' }
TOPlantedSeedTest >> testDeepTwin [

	self assert: (TOPlantedLibrary new shuffled: #( 1 2 3 4 5 )) sorted equals: #( 1 2 3 4 5 )
]

{ #category : 'tests' }
TOPlantedSeedTest >> testNear [

	self deny: (Random new nextInteger: 5) equals: 3
]

{ #category : 'tests' }
TOPlantedSeedTest >> testNearTwin [

	self assert: ((Random new nextInteger: 5) between: 1 and: 5)
]
