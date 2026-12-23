"
I test which files TOOutputFile replaces, on the disk, because a file system in memory has no links.
"
Class {
	#name : 'TOOutputFileTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder'
	],
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TOOutputFileTest >> make: aName with: aString [

	folder / aName writeStreamDo: [ :stream | stream << aString ].
	^ folder / aName
]

{ #category : 'running' }
TOOutputFileTest >> setUp [

	super setUp.
	folder := FileLocator temp asFileReference / ('testorder-output-' , (UUID new asString first: 8)).
	folder ensureCreateDirectory
]

{ #category : 'running' }
TOOutputFileTest >> tearDown [

	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
TOOutputFileTest >> testKeepsAFileBehindALink [

	| other link |
	other := self make: 'other.txt' with: 'work of the user'.
	link := folder / 'link.txt'.
	LibC runCommand: ('ln -s "{1}" "{2}"' format: {
				 other fullName.
				 link fullName }).
	self should: [ self write: link ] raise: TOError.
	self assert: link contents equals: 'work of the user'
]

{ #category : 'tests' }
TOOutputFileTest >> testKeepsAFileOfBytes [
	"An image is no text in any encoding."

	| other |
	other := folder / 'other.image'.
	other binaryWriteStreamDo: [ :stream | 0 to: 255 do: [ :each | stream nextPut: 255 - each ] ].
	self should: [ self write: other ] raise: TOError.
	self assert: other size equals: 256
]

{ #category : 'tests' }
TOOutputFileTest >> testKeepsAFolder [

	self should: [ self write: folder ] raise: TOError.
	self assert: folder isDirectory
]

{ #category : 'tests' }
TOOutputFileTest >> testKeepsAnotherFile [

	| other |
	other := self make: 'other.txt' with: 'work of the user'.
	self should: [ self write: other ] raise: TOError.
	self assert: other contents equals: 'work of the user'
]

{ #category : 'tests' }
TOOutputFileTest >> testNeedsTheFolderOfTheFile [
	"To know it before the long work is better than after it."

	self should: [ (TOOutputFile at: folder / 'none' / 'new.txt' mark: 'the mark') check ] raise: TOError
]

{ #category : 'tests' }
TOOutputFileTest >> testNewFile [

	self write: folder / 'new.txt'.
	self assert: (folder / 'new.txt') contents equals: 'the mark, new'
]

{ #category : 'tests' }
TOOutputFileTest >> testReplacesAnEmptyFile [
	"The command mktemp makes such files."

	self write: (self make: 'empty.txt' with: '').
	self assert: (folder / 'empty.txt') contents equals: 'the mark, new'
]

{ #category : 'tests' }
TOOutputFileTest >> testReplacesWhatItWrote [
	"The old text is longer, and nothing of it stays."

	self write: (self make: 'old.txt' with: 'the mark, and a text that is much longer').
	self assert: (folder / 'old.txt') contents equals: 'the mark, new'
]

{ #category : 'private' }
TOOutputFileTest >> write: aFile [

	(TOOutputFile at: aFile mark: 'the mark') write: [ :stream | stream << 'the mark, new' ]
]
