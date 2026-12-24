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

	"Windows lets only an administrator make such a link."

	| other link |
	TOWindows isActive ifTrue: [ ^ self skip ].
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
TOOutputFileTest >> testKeepsAFileThatSpeaksOfTestOrder [
	"Some lines begin like those of the files that TestOrder writes, and some are the same but at another place."

	| other |
	other := self make: 'Notes.changes' with: (String lf join: {
				          '"Notes"'.
				          'TestOrder wrote this code. I did not.'.
				          'test-order-runner: how to use it'.
				          'TestOrder wrote this report.'.
				          TOSnippet secondLine.
				          TORunFormat firstLine }).
	{
		TORun.
		TOReport.
		TOSnippet } do: [ :each | self should: [ (each outputAt: other) check ] raise: TOError ]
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
TOOutputFileTest >> testKeepsTheFilesOfAnImage [
	"The user can write any line in a changes file, also the one of a report, at its place."

	| changes |
	changes := self make: 'My.Changes' with: (String lf join: {
				            'VERSION:1.0'.
				            '"A comment'.
				            TOReport thirdLine.
				            'ends here."' }).
	self should: [ (TOReport outputAt: changes) check ] raise: TOError.
	self assert: changes contents lines size equals: 4.
	#( 'new.image' 'new.changes' 'new.sources' ) do: [ :each |
		self should: [ (TOReport outputAt: folder / each) check ] raise: TOError ]
]

{ #category : 'tests' }
TOOutputFileTest >> testNeedsTheFolderOfTheFile [
	"To know it before the long work is better than after it."

	self should: [ (TOOutputFile at: folder / 'none' / 'new.txt' line: 1 is: 'the mark') check ] raise: TOError
]

{ #category : 'tests' }
TOOutputFileTest >> testNewFile [

	self write: folder / 'new.txt'.
	self assert: (folder / 'new.txt') contents lines equals: #( 'the mark' 'new' )
]

{ #category : 'tests' }
TOOutputFileTest >> testReplacesAnEmptyFile [
	"The command mktemp makes such files."

	self write: (self make: 'empty.txt' with: '').
	self assert: (folder / 'empty.txt') contents lines equals: #( 'the mark' 'new' )
]

{ #category : 'tests' }
TOOutputFileTest >> testReplacesTheFilesOfItsKindOnly [
	"A name can hold a line end, and the parts of a file stay where they are."

	| test order investigation run files classes |
	test := TOTest
		        builderName: 'A'
		        className: 'A'
		        selector: 'testVictim'
		        index: 1
		        label: (String lf join: #( 'testVictim(' '!)' )).
	order := TOOrder suites: { (TOSuite named: 'One' tests: {
				          (TOTest named: 'A>>#testCulprit').
				          test }) }.
	run := TORun order: order.
	investigation := TOInvestigation
		                 run: run
		                 victim: test name
		                 oracle: (TOModelOracle rule: [ :names | names ifEmpty: [ #passes ] ifNotEmpty: [ #sameFailure ] ]).
	investigation
		explains: false;
		investigate.
	run writeTo: folder / 'one.run'.
	self make: 'report.md' with: (TOReport on: investigation) contents.
	self make: 'snippet.st' with: investigation snippet source.
	files := #( 'one.run' 'report.md' 'snippet.st' ) collect: [ :each | folder / each ].
	classes := {
		           TORun.
		           TOReport.
		           TOSnippet }.
	classes with: files do: [ :class :file |
			(class outputAt: file) check.
			files do: [ :other | other = file ifFalse: [ self should: [ (class outputAt: other) check ] raise: TOError ] ] ]
]

{ #category : 'tests' }
TOOutputFileTest >> testReplacesWhatItWrote [
	"The old text is longer, and nothing of it stays."

	self write: (self make: 'old.txt' with: 'the mark
and a text that is much longer').
	self assert: (folder / 'old.txt') contents lines equals: #( 'the mark' 'new' )
]

{ #category : 'private' }
TOOutputFileTest >> write: aFile [

	(TOOutputFile at: aFile line: 1 is: 'the mark') write: [ :stream |
			stream
				<< 'the mark';
				lf;
				<< 'new' ]
]
