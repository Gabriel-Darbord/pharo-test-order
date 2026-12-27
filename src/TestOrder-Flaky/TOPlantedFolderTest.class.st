"
My tests depend on the order of the files in a folder. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedFolderTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedFolderTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedFolderTest >> testDeep [

	self assert: (TOPlantedLibrary new joinedFiles: #( 'x' 'y' 'z' )) equals: 'xyz'
]

{ #category : 'tests' }
TOPlantedFolderTest >> testDeepTwin [

	self assert: (TOPlantedLibrary new joinedFiles: #( 'x' 'y' 'z' )) sorted equals: 'xyz'
]

{ #category : 'tests' }
TOPlantedFolderTest >> testNear [

	| folder |
	folder := FileLocator temp asFileReference / UUID new asString.
	folder ensureCreateDirectory.
	[
	#( 'a' 'b' 'c' ) do: [ :each | (folder / each) ensureCreateFile ].
	self assert: folder children first basename equals: 'a' ] ensure: [ folder ensureDeleteAll ]
]

{ #category : 'tests' }
TOPlantedFolderTest >> testNearTwin [

	| folder |
	folder := FileLocator temp asFileReference / UUID new asString.
	folder ensureCreateDirectory.
	[
	#( 'a' 'b' 'c' ) do: [ :each | (folder / each) ensureCreateFile ].
	self assertCollection: (folder children collect: [ :each | each basename ]) hasSameElements: #( 'a' 'b' 'c' ) ] ensure: [
		folder ensureDeleteAll ]
]
