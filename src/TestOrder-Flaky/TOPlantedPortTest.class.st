"
My tests depend on a fixed port. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedPortTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedPortTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedPortTest >> testDeep [

	self assert: (TOPlantedLibrary new greetingThrough: 41974) equals: 'hello'
]

{ #category : 'tests' }
TOPlantedPortTest >> testDeepTwin [

	self assert: (TOPlantedLibrary new greetingThrough: 0) equals: 'hello'
]

{ #category : 'tests' }
TOPlantedPortTest >> testNear [

	| server client accepted |
	server := Socket newTCP.
	client := Socket newTCP.
	[
		server listenOn: 41973 backlogSize: 5.
		client connectTo: #[ 127 0 0 1 ] port: 41973 waitForConnectionFor: 3.
		accepted := server waitForAcceptFor: 3.
		self assert: accepted isConnected ] ensure: [
			client destroy.
			accepted ifNotNil: [ accepted destroy ].
			server destroy ]
]

{ #category : 'tests' }
TOPlantedPortTest >> testNearTwin [

	| server client accepted |
	server := Socket newTCP.
	client := Socket newTCP.
	[
		server listenOn: 0 backlogSize: 5.
		client connectTo: #[ 127 0 0 1 ] port: server localPort waitForConnectionFor: 3.
		accepted := server waitForAcceptFor: 3.
		self assert: accepted isConnected ] ensure: [
			client destroy.
			accepted ifNotNil: [ accepted destroy ].
			server destroy ]
]
