"
My tests depend on an environment variable, `PLANTED_FOLDERS`. TOPlantedImage sets it, as a build server could do it, and the copies of the image get it. `testNear` needs it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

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

	self denyEmpty: TOPlantedLibrary new foldersToSearch
]

{ #category : 'tests' }
TOPlantedVariableTest >> testDeepTwin [

	self denyEmpty: (TOPlantedLibrary new foldersIn: (OSEnvironment current at: 'PLANTED_FOLDERS' ifAbsent: [ '/bin:/usr/bin' ]))
]

{ #category : 'tests' }
TOPlantedVariableTest >> testNear [

	self denyEmpty: (OSEnvironment current at: 'PLANTED_FOLDERS')
]

{ #category : 'tests' }
TOPlantedVariableTest >> testNearTwin [

	self denyEmpty: (OSEnvironment current at: 'PLANTED_FOLDERS' ifAbsent: [ 'no folder' ])
]

{ #category : 'tests' }
TOPlantedVariableTest >> testSetTwin [
	"It gives the variable a value itself, and so needs none from outside."

	OSEnvironment current at: 'PLANTED_NAME' put: 'mine'.
	self assert: (OSEnvironment current at: 'PLANTED_NAME') equals: 'mine'
]
