"
My tests depend on the garbage collector. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedCollectorTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedCollectorTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedCollectorTest >> testDeep [

	| library |
	library := TOPlantedLibrary new.
	library remember: 'note'.
	self assert: (library textOfNote: 1) equals: 'note'
]

{ #category : 'tests' }
TOPlantedCollectorTest >> testDeepTwin [

	| library note |
	library := TOPlantedLibrary new.
	note := library remember: 'note'.
	self assert: (library textOfNote: 1) equals: note contents
]

{ #category : 'tests' }
TOPlantedCollectorTest >> testNear [

	| weak |
	weak := WeakArray with: Object new.
	self assert: weak size equals: 1.
	self assert: weak first isNotNil
]

{ #category : 'tests' }
TOPlantedCollectorTest >> testNearTwin [

	| object weak |
	object := Object new.
	weak := WeakArray with: object.
	self assert: weak size equals: 1.
	self assert: weak first identicalTo: object
]
