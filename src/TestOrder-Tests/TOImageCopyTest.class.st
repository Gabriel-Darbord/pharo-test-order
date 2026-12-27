"
I test how a copy of an image is made, run, stopped and deleted, on the system that runs me. The name of the folder has a space, a quote and a letter that is not in ASCII, because the scripts must quote it.
"
Class {
	#name : 'TOImageCopyTest',
	#superclass : 'TestCase',
	#instVars : [
		'parent',
		'copy'
	],
	#category : 'TestOrder-Tests-Images',
	#package : 'TestOrder-Tests',
	#tag : 'Images'
}

{ #category : 'accessing' }
TOImageCopyTest class >> resources [

	^ { TOPlantedImage }
]

{ #category : 'running' }
TOImageCopyTest >> setUp [

	super setUp.
	parent := FileLocator temp asFileReference / ('it''s a [cop{1}] {2}' format: {
			           (Character codePoint: 233).
			           (UUID new asString first: 8) }).
	parent ensureCreateDirectory.
	copy := TOImageCopy in: parent / 'copy' image: TOPlantedImage current imageFile vm: Smalltalk vm fullPath asFileReference
]

{ #category : 'running' }
TOImageCopyTest >> tearDown [

	copy delete.
	parent ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
TOImageCopyTest >> testDelete [

	copy
		start: '1 printString. ' limit: 60;
		waitUntilFinished;
		delete.
	self deny: (parent / 'copy') exists
]

{ #category : 'tests' }
TOImageCopyTest >> testError [

	copy
		start: 'self error: ''This goes wrong''. ' limit: 60;
		waitUntilFinished.
	self assert: copy exitCode equals: 1.
	self assert: (copy output includesSubstring: 'This goes wrong')
]

{ #category : 'tests' }
TOImageCopyTest >> testLimit [

	copy
		start: '1 minute wait. ' limit: 3;
		waitUntilFinished.
	self assert: copy isTimedOut
]

{ #category : 'tests' }
TOImageCopyTest >> testReadsAFile [

	copy
		start: 'Stdio stdout << (FileLocator workingDirectory / ''letters.txt'') contents. '
		files: { ('letters.txt' -> [ :stream | stream << 'abc' ]) }
		limit: 60.
	copy waitUntilFinished.
	self assert: copy output equals: 'abc'
]

{ #category : 'tests' }
TOImageCopyTest >> testRunsInItsFolder [
	"The home and the folder for temporary files are its own too."

	copy
		start:
			'#( workingDirectory home temp ) do: [ :each | Stdio stdout << (FileLocator perform: each) asFileReference fullName asFileReference basename; lf ]. '
		limit: 60;
		waitUntilFinished.
	self assert: copy output lines equals: #( 'copy' 'home' 'tmp' ).
	self assert: copy exitCode equals: 0.
	self deny: copy isTimedOut
]

{ #category : 'tests' }
TOImageCopyTest >> testServersAreStoppedOnWindows [
	"The planted image has no server. So this checks the order of things only: the servers stop before the script runs."

	copy
		start: '| count | count := ZnServer managedServers size. Stdio stdout << count printString. ' limit: 60;
		waitUntilFinished.
	self assert: copy output equals: '0'.
	self assert: ((copy contentsOf: 'script.st') includesSubstring: 'server stop') equals: TOWindows isActive
]

{ #category : 'tests' }
TOImageCopyTest >> testStop [

	copy
		start: '1 minute wait. ' limit: 60;
		stop.
	self assert: copy isFinished.
	self deny: copy isTimedOut
]
