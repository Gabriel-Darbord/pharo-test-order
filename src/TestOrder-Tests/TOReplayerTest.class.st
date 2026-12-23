"
I test TOReplayer with real copies of an image: the four verdicts, and that the copies come and go without a change to the image of the user.
"
Class {
	#name : 'TOReplayerTest',
	#superclass : 'TestCase',
	#instVars : [
		'replayer'
	],
	#category : 'TestOrder-Tests-Images',
	#package : 'TestOrder-Tests',
	#tag : 'Images'
}

{ #category : 'accessing' }
TOReplayerTest class >> resources [

	^ { TOPlantedImage }
]

{ #category : 'accessing' }
TOReplayerTest >> defaultTimeLimit [

	^ 30 minutes
]

{ #category : 'private' }
TOReplayerTest >> filesOfTheImage [
	"Answer the names of the files next to the image, and a hash of all their bytes, which the virtual machine computes."

	^ (replayer imageFile parent files collect: [ :each |
		   each basename -> (each binaryReadStreamDo: [ :stream | stream upToEnd hash ]) ]) asDictionary
]

{ #category : 'private' }
TOReplayerTest >> orderOf: names [

	^ TOOrder suites: { (TOPlantedImage current suite: 'Planted' of: names) }
]

{ #category : 'running' }
TOReplayerTest >> setUp [

	super setUp.
	replayer := TOPlantedImage current replayer
]

{ #category : 'tests' }
TOReplayerTest >> testCopiesAreDeleted [

	| parent mine |
	parent := FileLocator temp asFileReference / ('testorder-parent-' , (UUID new asString first: 8)).
	mine := parent / 'copy-1'.
	mine ensureCreateDirectory.
	[
		replayer parent: parent.
		self assert: (self verdictOf: #( 'TOPlantedOneCulpritTest>>#testNeedsNoMark' ) expecting: nil) isPass.
		self assertCollection: parent children hasSameElements: { mine } ] ensure: [ parent ensureDeleteAll ]
]

{ #category : 'tests' }
TOReplayerTest >> testFolderThatIsThereIsKept [
	"The replayer refuses a folder that it did not make, and must not delete it either."

	| folder marker |
	#( 1 2 3 )
		with: {
				[ replayer list: #(  ) ].
				[ replayer logOf: (TOPlan order: (self orderOf: #( 'TOPlantedAloneTest>>#testAddsNumbers' ))) ].
				[ replayer logOfSnippet: (TOSnippet order: (self orderOf: #( 'TOPlantedAloneTest>>#testAddsNumbers' ))) ] }
		do: [ :number :action |
				folder := replayer folder / ('copy-' , number asString).
				folder ensureCreateDirectory.
				marker := folder / 'mine.txt'.
				marker writeStreamDo: [ :stream | stream << 'mine' ].
				[
					self should: action raise: TOError.
					self assert: marker exists ] ensure: [ replayer folder ensureDeleteAll ] ]
]

{ #category : 'tests' }
TOReplayerTest >> testImageIsOnlyRead [

	| before |
	before := self filesOfTheImage.
	self verdictOf: #( 'TOPlantedElsewhereTest>>#testCompilesGreeting' 'TOPlantedGreeterTest>>#testGreets' ) expecting: nil.
	self assert: self filesOfTheImage equals: before
]

{ #category : 'tests' }
TOReplayerTest >> testImageWithoutChangesFile [

	| memory |
	memory := FileSystem memory / 'only.image'.
	memory ensureCreateFile.
	self should: [ TOReplayer image: memory ] raise: TOError
]

{ #category : 'tests' }
TOReplayerTest >> testListingThatIsStopped [
	"To list all the tests of an image takes longer than a second. A part of them must not pass for all of them."

	replayer limit: 1.
	self
		should: [ replayer list: #( #( 'pattern' '.*' ) ) ]
		raise: TOError
		whoseDescriptionIncludes: 'the time limit was reached'
		description: 'The error says why'
]

{ #category : 'tests' }
TOReplayerTest >> testRunBreaks [

	| verdict |
	replayer limit: 3.
	verdict := self verdictOf: #( 'TOPlantedHangingTest>>#testHangs' 'TOPlantedHangingTest>>#testIsNotReached' ) expecting: nil.
	self assert: verdict isBroken.
	self assert: verdict reason equals: 'the time limit was reached while TOPlantedHangingTest>>#testHangs was running'
]

{ #category : 'tests' }
TOReplayerTest >> testRunsAreStoppedWhenTheAnswerIsKnown [

	| hangs passes ended |
	hangs := TOPlan order: (self orderOf: #( 'TOPlantedHangingTest>>#testHangs' )).
	passes := TOPlan order: (self orderOf: #( 'TOPlantedHangingTest>>#testJoinsStrings' )).
	ended := OrderedCollection new.
	replayer workers: 2.
	replayer
		run: {
				hangs.
				passes.
				hangs }
		do: [ :index :log | ended add: index ]
		while: [ ended isEmpty ].
	self assert: ended asArray equals: #( 2 ).
	self deny: replayer folder exists
]

{ #category : 'tests' }
TOReplayerTest >> testSameTextAtAnotherPlace [
	"The two failed assertions of the victim have the same text."

	| alone |
	alone := (self verdictOf: #( 'TOPlantedTwiceTest>>#testChecksTwice' ) expecting: nil) result.
	self assert: alone assertion equals: 'TOPlantedTwiceTest>>#testChecksTwice: self assert: right (number 1 of 2)'.
	self assert:
		(self verdictOf: #( 'TOPlantedTwiceTest>>#testLeavesMark' 'TOPlantedTwiceTest>>#testChecksTwice' ) expecting: alone)
			isOtherFailure
]

{ #category : 'tests' }
TOReplayerTest >> testSnippetFailsInAnotherWay [
	"The exception, the class and the selector are the ones that are expected, and only the assertion is another one."

	| expected snippet |
	expected := (self verdictOf: #( 'TOPlantedTwiceTest>>#testLeavesMark' 'TOPlantedTwiceTest>>#testChecksTwice' ) expecting: nil)
		            result.
	snippet := TOSnippet order: (self orderOf: #( 'TOPlantedTwiceTest>>#testChecksTwice' )).
	self assert: ((replayer logOfSnippet: snippet) verdictExpecting: expected) isOtherFailure.
	self deny: ((TOOracle on: replayer)
			 expected: expected;
			 doesReproduce: snippet)
]

{ #category : 'tests' }
TOReplayerTest >> testSnippetFailsInTheSameWay [

	| names snippet |
	names := #( 'TOPlantedOneCulpritTest>>#testLeavesMark' 'TOPlantedOneCulpritTest>>#testNeedsNoMark' ).
	snippet := TOSnippet order: (self orderOf: names).
	self assert: ((replayer logOfSnippet: snippet) verdictExpecting: (self verdictOf: names expecting: nil) result) isReproduction
]

{ #category : 'tests' }
TOReplayerTest >> testSnippetIsReadAsTheCommandReadsIt [
	"The code is right for the compiler, and the command st would cut it in two."

	| snippet |
	snippet := TOBrokenSnippet order: (self orderOf: #( 'TOPlantedOneCulpritTest>>#testNeedsNoMark' )).
	self assert: ((replayer logOfSnippet: snippet) verdictExpecting: nil) isBroken
]

{ #category : 'tests' }
TOReplayerTest >> testSnippetPasses [

	| snippet |
	snippet := TOSnippet order: (self orderOf: #( 'TOPlantedOneCulpritTest>>#testNeedsNoMark' )).
	self assert: ((replayer logOfSnippet: snippet) verdictExpecting: nil) isPass
]

{ #category : 'tests' }
TOReplayerTest >> testSnippetThatBreaks [
	"The image has no such class, so the code fails before its last test."

	| snippet verdict |
	snippet := TOSnippet order:
		           (TOOrder suites: { (TOSuite named: 'One' tests: { (TOTest named: 'TOPlantedNothingTest>>#testNothing') }) }).
	verdict := (replayer logOfSnippet: snippet) verdictExpecting: nil.
	self assert: verdict isBroken.
	self assert: (verdict reason includesSubstring: 'the snippet failed outside of its last test')
]

{ #category : 'tests' }
TOReplayerTest >> testSnippetWithSpecialCharacters [
	"The command st ends a piece of code at each exclamation mark, also inside a comment."

	| names suite snippet |
	names := #( 'TOPlantedOneCulpritTest>>#testLeavesMark' 'TOPlantedOneCulpritTest>>#testNeedsNoMark' ).
	suite := TOPlantedImage current suite: (String lf join: #( 'Important! "One"!!' 'Two' )) of: names.
	snippet := TOSnippet order: (TOOrder suites: { suite }).
	self deny: (snippet source includes: $!).
	self assert: ((replayer logOfSnippet: snippet) verdictExpecting: (self verdictOf: names expecting: nil) result) isReproduction
]

{ #category : 'tests' }
TOReplayerTest >> testVictimFailsInAnotherWay [

	| expected |
	expected := (self verdictOf: #( 'TOPlantedAloneTest>>#testAlwaysFails' ) expecting: nil) result.
	self assert:
		(self verdictOf: #( 'TOPlantedOneCulpritTest>>#testLeavesMark' 'TOPlantedOneCulpritTest>>#testNeedsNoMark' ) expecting: expected)
			isOtherFailure
]

{ #category : 'tests' }
TOReplayerTest >> testVictimFailsInTheSameWay [

	| names first |
	names := #( 'TOPlantedOneCulpritTest>>#testLeavesMark' 'TOPlantedOneCulpritTest>>#testNeedsNoMark' ).
	first := self verdictOf: names expecting: nil.
	self assert: first result exceptionName equals: 'TestFailure'.
	self assert: (first result assertion includesSubstring: 'TOPlantedOneCulpritTest>>#testNeedsNoMark').
	self assert: (self verdictOf: names expecting: first result) isReproduction
]

{ #category : 'tests' }
TOReplayerTest >> testVictimPasses [

	self assert: (self verdictOf: #( 'TOPlantedOneCulpritTest>>#testNeedsNoMark' ) expecting: nil) isPass
]

{ #category : 'tests' }
TOReplayerTest >> testVictimThatTheImageHasNot [

	| order verdict |
	order := TOOrder suites: { (TOSuite named: 'One' tests: { (TOTest named: 'TOPlantedAloneTest>>#testIsNotThere') }) }.
	verdict := (replayer logOf: (TOPlan order: order)) verdictExpecting: nil.
	self assert: verdict isBroken.
	self assert: (verdict reason includesSubstring: 'testIsNotThere')
]

{ #category : 'private' }
TOReplayerTest >> verdictOf: names expecting: aResult [

	^ (replayer logOf: (TOPlan order: (self orderOf: names))) verdictExpecting: aResult
]
