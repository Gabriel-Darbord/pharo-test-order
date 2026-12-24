"
My tests depend on an environment variable. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedVariableTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedVariableTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedVariableTest >> testDeep [

	self denyEmpty: TOPlantedLibrary new foldersOfPath
]

{ #category : 'tests' }
TOPlantedVariableTest >> testDeepTwin [

	self denyEmpty: (TOPlantedLibrary new foldersIn: (OSEnvironment current at: 'PATH' ifAbsent: [ '/bin:/usr/bin' ]))
]

{ #category : 'tests' }
TOPlantedVariableTest >> testNear [

	self denyEmpty: (OSEnvironment current at: 'PATH')
]

{ #category : 'tests' }
TOPlantedVariableTest >> testNearTwin [

	self denyEmpty: (OSEnvironment current at: 'PATH' ifAbsent: [ 'no path' ])
]
