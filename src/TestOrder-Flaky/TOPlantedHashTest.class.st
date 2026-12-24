"
My tests depend on identity hashes. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedHashTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedHashTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedHashTest >> testDeep [

	self assert: (TOPlantedLibrary new namesOfGroups: #( 'one' 'two' )) first equals: 'one'
]

{ #category : 'tests' }
TOPlantedHashTest >> testDeepTwin [

	self assert: (TOPlantedLibrary new namesOfGroups: #( 'one' 'two' )) sorted equals: #( 'one' 'two' )
]

{ #category : 'tests' }
TOPlantedHashTest >> testNear [

	| objects |
	objects := (1 to: 2) collect: [ :each | Object new ].
	self assert: objects asSet asArray first identicalTo: objects first
]

{ #category : 'tests' }
TOPlantedHashTest >> testNearTwin [

	| objects |
	objects := (1 to: 2) collect: [ :each | Object new ].
	self assertCollection: objects asSet asArray hasSameElements: objects
]
