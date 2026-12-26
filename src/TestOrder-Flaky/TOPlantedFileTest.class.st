"
My tests depend on a fixed name in the folder for temporary files. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedFileTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedFileTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedFileTest >> testDeep [

	self assert: (TOPlantedLibrary new export: #( 'one' 'two' ) to: FileLocator temp asFileReference / 'planted export') equals: 2
]

{ #category : 'tests' }
TOPlantedFileTest >> testDeepTwin [

	self
		assert: (TOPlantedLibrary new
				 export: #( 'one' 'two' )
				 to: FileLocator temp asFileReference / ('planted export ' , UUID new asString))
		equals: 2
]

{ #category : 'tests' }
TOPlantedFileTest >> testNear [

	| file |
	file := FileLocator temp asFileReference / 'planted.txt'.
	file ensureDelete.
	file writeStreamDo: [ :stream | stream << 'planted' ].
	[ self assert: file contents equals: 'planted' ] ensure: [ file ensureDelete ]
]

{ #category : 'tests' }
TOPlantedFileTest >> testNearTwin [

	| file |
	file := FileReference newTempFilePrefix: 'planted' suffix: '.txt'.
	file writeStreamDo: [ :stream | stream << 'planted' ].
	[ self assert: file contents equals: 'planted' ] ensure: [ file ensureDelete ]
]
