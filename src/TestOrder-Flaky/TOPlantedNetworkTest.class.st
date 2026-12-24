"
My tests depend on the network. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedNetworkTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedNetworkTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedNetworkTest >> testDeep [

	self assert: (TOPlantedLibrary new firstBytesFrom: 'files.pharo.org') equals: 'HTTP'
]

{ #category : 'tests' }
TOPlantedNetworkTest >> testDeepTwin [

	self assert: (TOPlantedLibrary new hostOf: 'http://files.pharo.org/image') equals: 'files.pharo.org'
]

{ #category : 'tests' }
TOPlantedNetworkTest >> testNear [

	self assert: (NetNameResolver addressForName: 'files.pharo.org' timeout: 10) size equals: 4
]

{ #category : 'tests' }
TOPlantedNetworkTest >> testNearTwin [

	self assert: (NetNameResolver addressForName: 'localhost' timeout: 10) size equals: 4
]
