"
My tests depend on the clock of the files, which is some milliseconds behind. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedFileClockTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.

"
Class {
	#name : 'TOPlantedFileClockTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedFileClockTest >> testDeep [

	self assert: (TOPlantedLibrary new secondsToNewFileIn: FileLocator temp asFileReference) >= 0
]

{ #category : 'tests' }
TOPlantedFileClockTest >> testDeepTwin [

	self assert: (TOPlantedLibrary new secondsToNewFileIn: FileLocator temp asFileReference) >= -1
]

{ #category : 'tests' }
TOPlantedFileClockTest >> testNear [

	| file before |
	file := FileReference newTempFilePrefix: 'planted' suffix: '.txt'.
	before := DateAndTime now asSeconds.
	file writeStreamDo: [ :stream | stream << 'planted' ].
	[ self assert: file modificationTime asSeconds >= before ] ensure: [ file ensureDelete ]
]

{ #category : 'tests' }
TOPlantedFileClockTest >> testNearTwin [

	| file before |
	file := FileReference newTempFilePrefix: 'planted' suffix: '.txt'.
	before := DateAndTime now asSeconds - 1.
	file writeStreamDo: [ :stream | stream << 'planted' ].
	[ self assert: file modificationTime asSeconds >= before ] ensure: [ file ensureDelete ]
]
