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
