"
I check that TestOrder finds the answers of the planted cases, which are written in the comments of their classes. The runs are real ones, in copies of an image.

A search that is right once can be right by luck, so each of my tests can repeat it. The environment variable TESTORDER_REPETITIONS says how many times, 1 by default:

	TESTORDER_REPETITIONS=10 pharo Pharo.image test 'TestOrder-Tests'
"
Class {
	#name : 'TOPlantedCasesTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Tests-Images',
	#package : 'TestOrder-Tests',
	#tag : 'Images'
}

{ #category : 'accessing' }
TOPlantedCasesTest class >> repetitions [

	^ (OSEnvironment current at: 'TESTORDER_REPETITIONS' ifAbsent: [ '1' ]) asInteger
]

{ #category : 'accessing' }
TOPlantedCasesTest class >> resources [

	^ { TOPlantedImage }
]

{ #category : 'private' }
TOPlantedCasesTest >> assert: anInvestigation explains: texts [
	"One text for each culprit: what decides."

	self
		assert:
		(anInvestigation explanations collect: [ :each | '; ' join: (each deciding collect: [ :one | one description ]) ] as: Array)
		equals: texts
]

{ #category : 'private' }
TOPlantedCasesTest >> assert: anInvestigation finds: names [

	self assert: anInvestigation status equals: #found.
	self assert: (anInvestigation culprits collect: [ :each | each name ] as: Array) equals: names.
	self assert: anInvestigation final isAlwaysReproduction.
	anInvestigation leftOut do: [ :each | self assert: each isAlwaysPass ].
	self assert: anInvestigation snippetFails
]

{ #category : 'accessing' }
TOPlantedCasesTest >> defaultTimeLimit [
	"Each test starts many images."

	^ 60 minutes
]

{ #category : 'private' }
TOPlantedCasesTest >> investigate: suites checking: aBlock [

	self investigate: suites replayer: self replayer checking: aBlock
]

{ #category : 'private' }
TOPlantedCasesTest >> investigate: suites replayer: aReplayer checking: aBlock [
	"Each suite is an association of a name and the names of its tests. The victim is the last test."

	self class repetitions timesRepeat: [
			| order investigation |
			order := TOOrder suites: (suites collect: [ :each | TOPlantedImage current suite: each key of: each value ]).
			investigation := TOInvestigation run: (TORun order: order) victim: order victim name replayer: aReplayer.
			investigation investigate.
			aBlock value: investigation ]
]

{ #category : 'private' }
TOPlantedCasesTest >> replayer [

	^ TOPlantedImage current replayer
]

{ #category : 'tests' }
TOPlantedCasesTest >> testChangeFarInsideAValue [
	"A change that a short text of the value does not show: far down, in a large collection, at the end of a long text, two parts that change places, or a symbol that becomes a string."

	#( 'Chain' 'testChangesTheChain' 'testChainIsAsItWas' 'Table' 'testChangesTheTable' 'testTableIsAsItWas' 'List' 'testChangesTheList'
	   'testListIsAsItWas' 'Letters' 'testChangesTheLetters' 'testLettersAreAsTheyWere' 'Drawers' 'testExchangesTwoDrawers'
	   'testDrawersAreInTheirPlaces' 'Modes' 'testChangesAMode' 'testModesAreSymbols' )
		groupsOf: 3
		atATimeDo: [ :variable :culprit :victim |
				self
					investigate: { ('Planted' -> {
							 'TOPlantedOneCulpritTest>>#testAddsNumbers'.
							 ('TOPlantedDeepTest>>#' , culprit).
							 ('TOPlantedDeepTest>>#' , victim) }) }
					checking: [ :investigation |
							self assert: investigation finds: { ('TOPlantedDeepTest>>#' , culprit) }.
							self
								assert: investigation
								explains:
								{ ('The variable TOPlantedDeepTest>>{1}: something in its value changed, too far inside to show it here' format:
									 { variable }) } ] ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testCulpritInAnotherPackage [

	self
		investigate: {
				('TestOrder-Planted-Elsewhere'
				 -> #( 'TOPlantedElsewhereTest>>#testJoinsStrings' 'TOPlantedElsewhereTest>>#testCompilesGreeting'
					    'TOPlantedElsewhereTest>>#testReversesArrays' )).
				('TestOrder-Planted'
				 ->
				 #( 'TOPlantedGreeterTest>>#testAddsNumbers' 'TOPlantedGreeterTest>>#testJoinsStrings'
				    'TOPlantedGreeterTest>>#testGreets' )) }
		checking: [ :investigation |
				self assert: investigation finds: #( 'TOPlantedElsewhereTest>>#testCompilesGreeting' ).
				self
					assert: (investigation explanations first deciding collect: [ :each | each name ] as: Array)
					equals: #( 'TOPlantedGreeter>>#greeting' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testCulpritThatLeavesAString [
	"The string has the letters of the symbol that was there."

	self
		investigate: { ('Planted'
			 ->
				 #( 'TOPlantedOneCulpritTest>>#testAddsNumbers' 'TOPlantedSymbolTest>>#testLeavesAString'
				    'TOPlantedOneCulpritTest>>#testJoinsStrings' 'TOPlantedSymbolTest>>#testModeIsASymbol' )) }
		checking: [ :investigation |
				self assert: investigation finds: #( 'TOPlantedSymbolTest>>#testLeavesAString' ).
				self assert: investigation explains: #( 'The variable TOPlantedSymbolTest>>Mode: the value "#''fast''" became "''fast''"' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testCulpritThatLeavesASubscription [

	self
		investigate:
			{ ('Planted' -> #( 'TOPlantedSubscriptionTest>>#testAddsNumbers' 'TOPlantedSubscriptionTest>>#testLeavesSubscription'
			    'TOPlantedSubscriptionTest>>#testJoinsStrings' 'TOPlantedSubscriptionTest>>#testNeedsNoSubscription' )) }
		checking: [ :investigation |
				self assert: investigation finds: #( 'TOPlantedSubscriptionTest>>#testLeavesSubscription' ).
				self assert: (investigation explanations first deciding collect: [ :each | each kind ] as: Array) equals: #( 'announcement' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testCulpritThatLeavesTwoSubscriptions [
	"Undoing one of them must not undo the other one, or the answer is right for one victim only."

	#( 'TOPlantedTwoSubscriptionsTest>>#testNeedsNoSubscriptionToAdditions'
	   'The subscription of ClassAdded to TOPlantedTwoSubscriptionsTest was added'
	   'TOPlantedTwoSubscriptionsTest>>#testNeedsNoSubscriptionToRemovals'
	   'The subscription of ClassRemoved to TOPlantedTwoSubscriptionsTest was added' ) pairsDo: [ :victim :change |
			self
				investigate: { ('Planted' -> {
						 'TOPlantedTwoSubscriptionsTest>>#testAddsNumbers'.
						 'TOPlantedTwoSubscriptionsTest>>#testLeavesTwoSubscriptions'.
						 victim }) }
				checking: [ :investigation |
						self assert: investigation finds: #( 'TOPlantedTwoSubscriptionsTest>>#testLeavesTwoSubscriptions' ).
						self assert: investigation explains: { change } ] ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testCulpritThatSkips [

	self
		investigate: { ('Planted' -> #( 'TOPlantedSkippedTest>>#testAddsNumbers' 'TOPlantedSkippedTest>>#testLeavesMarkAndSkips'
			    'TOPlantedSkippedTest>>#testNeedsNoMark' )) }
		checking: [ :investigation |
				self assert: investigation finds: #( 'TOPlantedSkippedTest>>#testLeavesMarkAndSkips' ).
				self
					assert: investigation
					explains: #( 'The variable TOPlantedSkippedTest>>Mark: the value "nil" became "''left by a test''"' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testOneCulprit [

	self
		investigate: { ('Planted' -> #( 'TOPlantedOneCulpritTest>>#testAddsNumbers' 'TOPlantedOneCulpritTest>>#testLeavesMark'
			    'TOPlantedOneCulpritTest>>#testJoinsStrings' 'TOPlantedOneCulpritTest>>#testReversesArrays'
			    'TOPlantedOneCulpritTest>>#testNeedsNoMark' )) }
		checking: [ :investigation |
				self assert: investigation finds: #( 'TOPlantedOneCulpritTest>>#testLeavesMark' ).
				self assertEmpty: investigation hiders.
				self
					assert: investigation
					explains: #( 'The variable TOPlantedOneCulpritTest>>Mark: the value "nil" became "''left by a test''"' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testOneInstanceThatRunsTwice [
	"The culprit is the first run of the victim itself."

	self
		investigate: { ('Planted' -> #( 'TOPlantedInstanceTest>>#testIsAnotherInstance' 'TOPlantedOneCulpritTest>>#testAddsNumbers'
			    'TOPlantedInstanceTest>>#testIsAnotherInstance' )) }
		checking: [ :investigation | self assert: investigation finds: #( 'TOPlantedInstanceTest>>#testIsAnotherInstance' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testOneOfTwoCulpritsIsEnough [

	self
		investigate: { ('Planted'
			 ->
				 #( 'TOPlantedOneOfTwoTest>>#testLeavesGlobal' 'TOPlantedOneOfTwoTest>>#testAddsNumbers'
				    'TOPlantedOneOfTwoTest>>#testLeavesGlobalToo' 'TOPlantedOneOfTwoTest>>#testJoinsStrings'
				    'TOPlantedOneOfTwoTest>>#testNeedsNoGlobal' )) }
		checking: [ :investigation |
				self assert: investigation culprits size equals: 1.
				self
					assertCollection: #( 'TOPlantedOneOfTwoTest>>#testLeavesGlobal' 'TOPlantedOneOfTwoTest>>#testLeavesGlobalToo' )
					includesAll: (investigation culprits collect: [ :each | each name ]).
				self assert: investigation finds: { investigation culprits first name }.
				self assert: investigation explains: #( 'The global TOPlantedGlobal was added' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testOneTestHidesTheFailure [

	self
		investigate: { ('Planted'
			 -> #( 'TOPlantedHiddenTest>>#testCleansMark' 'TOPlantedHiddenTest>>#testAddsNumbers' 'TOPlantedHiddenTest>>#testLeavesMark'
				    'TOPlantedHiddenTest>>#testJoinsStrings' 'TOPlantedHiddenTest>>#testNeedsNoMark' )) }
		checking: [ :investigation |
				| hider |
				self assert: investigation finds: #( 'TOPlantedHiddenTest>>#testLeavesMark' ).
				self assert: investigation hiders size equals: 1.
				self assertEmpty: investigation unstableHiders.
				hider := investigation hiders first.
				self assert: hider place equals: 'right before the victim'.
				self assert: (hider tests collect: [ :each | each name ] as: Array) equals: #( 'TOPlantedHiddenTest>>#testCleansMark' ).
				self assert: hider tally size equals: investigation repeats ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testParametrizedCulprit [

	self
		investigate: { ('Planted'
			 -> #( 'TOPlantedParametrizedTest>>#testLeavesNumber(#number->1)' 'TOPlantedParametrizedTest>>#testNumberIsSmall(#number->1)'
				    'TOPlantedParametrizedTest>>#testLeavesNumber(#number->2)' 'TOPlantedParametrizedTest>>#testNumberIsSmall(#number->2)'
				    'TOPlantedParametrizedTest>>#testLeavesNumber(#number->3)' 'TOPlantedParametrizedTest>>#testNeedsNoTwo(#number->1)' )) }
		checking: [ :investigation |
				self assert: investigation finds: #( 'TOPlantedParametrizedTest>>#testLeavesNumber(#number->2)' ).
				self assert: investigation explains: #( 'The variable TOPlantedParametrizedTest>>Seen: the value "nil" became "Array(2)"' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testResourceIsNewInEachSuite [
	"The same tests in two suites: the resource is reset between them."

	self
		investigate: {
				('First' -> #( 'TOPlantedResourceTest>>#testAddsItem' )).
				('Second' -> #( 'TOPlantedResourceTest>>#testNeedsOneItem' )) }
		checking: [ :investigation | self assert: investigation status equals: #notReproduced ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testResourceThatCleansTooEarly [
	   "The resource is ready before the culprit runs, in a replay and in the snippet. Only the victim uses it."

	   self
		   investigate: { ('Planted' -> #( 'TOPlantedMarkingTest>>#testLeavesMark' 'TOPlantedCleanedTest>>#testNeedsNoMark' )) }
		   checking: [ :investigation |
				   self assert: investigation finds: #( 'TOPlantedMarkingTest>>#testLeavesMark' ).
				   self
					   assert: investigation
					   explains: #( 'The variable TOPlantedCleanedTest>>Mark: the value "nil" became "''left by a test''"' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testRunThatHangs [
	"The copies are killed when the time is over."

	self
		investigate: { ('Planted'
			 -> #( 'TOPlantedHangingTest>>#testJoinsStrings' 'TOPlantedHangingTest>>#testHangs' 'TOPlantedHangingTest>>#testIsNotReached' )) }
		replayer: (self replayer
				 limit: 5;
				 yourself)
		checking: [ :investigation |
				self assert: investigation status equals: #broken.
				self assert: (investigation brokenReason includesSubstring: 'TOPlantedHangingTest>>#testHangs').
				self assertEmpty: investigation culprits ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testSharedResource [

	self
		investigate: { ('Planted'
			 ->
				 #( 'TOPlantedResourceTest>>#testReadsFirstItem' 'TOPlantedResourceTest>>#testAddsItem' 'TOPlantedResourceTest>>#testAddsNumbers'
				    'TOPlantedResourceTest>>#testNeedsOneItem' )) }
		checking: [ :investigation |
				self assert: investigation finds: #( 'TOPlantedResourceTest>>#testAddsItem' ).
				self
					assert: (investigation explanations first deciding collect: [ :each | each name ] as: Array)
					equals: #( 'TOPlantedResource class>>current' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testTwoCulpritsThatAreBothNeeded [

	self
		investigate: { ('Planted' -> #( 'TOPlantedTwoCulpritsTest>>#testLeavesLeft' 'TOPlantedTwoCulpritsTest>>#testAddsNumbers'
			    'TOPlantedTwoCulpritsTest>>#testLeavesRight' 'TOPlantedTwoCulpritsTest>>#testJoinsStrings'
			    'TOPlantedTwoCulpritsTest>>#testNeedsOneSideAtMost' )) }
		checking: [ :investigation |
				self
					assert: investigation
					finds: #( 'TOPlantedTwoCulpritsTest>>#testLeavesLeft' 'TOPlantedTwoCulpritsTest>>#testLeavesRight' ).
				self assert: investigation explains: #( 'The variable TOPlantedTwoCulpritsTest class>>left: the value "nil" became "true"'
					   'The variable TOPlantedTwoCulpritsTest class>>right: the value "nil" became "true"' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testTwoInstancesOfATest [
	"The same tests as in testOneInstanceThatRunsTwice, but no instance runs twice."

	self class repetitions timesRepeat: [
			| test order investigation |
			test := TOPlantedImage current testNamed: 'TOPlantedInstanceTest>>#testIsAnotherInstance'.
			order := TOOrder suites: { (TOSuite named: 'Planted' tests: {
						          test.
						          (test builtAfter: { test }) }) }.
			investigation := TOInvestigation
				                 run: (TORun order: order)
				                 victim: 'TOPlantedInstanceTest>>#testIsAnotherInstance (instance 2)'
				                 replayer: self replayer.
			investigation investigate.
			self assert: investigation status equals: #notReproduced.
			self assert: investigation whole isAlwaysPass.
			self assert: ((self replayer logOfSnippet: (TOSnippet order: order)) verdictExpecting: nil) isPass ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testVictimThatFailsAlone [

	self
		investigate: { ('Planted'
			 -> #( 'TOPlantedAloneTest>>#testAddsNumbers' 'TOPlantedAloneTest>>#testJoinsStrings' 'TOPlantedAloneTest>>#testAlwaysFails' )) }
		checking: [ :investigation |
				self assert: investigation status equals: #failsAlone.
				self assertEmpty: investigation culprits ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testVictimThatFailsAtRandom [

	self
		investigate: { ('Planted'
			 -> #( 'TOPlantedRandomTest>>#testAddsNumbers' 'TOPlantedRandomTest>>#testJoinsStrings'
			    'TOPlantedRandomTest>>#testIsLucky' )) }
		checking: [ :investigation |
				self assert: investigation status equals: #unstable.
				self assertEmpty: investigation culprits ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testVictimThatFailsInItsProcess [

	self
		investigate: { ('Planted' -> #( 'TOPlantedForkingTest>>#testLeavesMark' 'TOPlantedForkingTest>>#testStartsAProcess' )) }
		checking: [ :investigation |
				self assert: investigation finds: #( 'TOPlantedForkingTest>>#testLeavesMark' ).
				self
					assert: investigation
					explains: #( 'The variable TOPlantedForkingTest>>Mark: the value "nil" became "''left by a test''"' ) ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testVictimThatFailsInTwoWays [

	self
		investigate: { ('Planted' -> #( 'TOPlantedTwiceTest>>#testLeavesMark' 'TOPlantedTwiceTest>>#testChecksTwice' )) }
		checking: [ :investigation |
				self assert: investigation status equals: #notConfirmed.
				self assert: investigation whole isAlwaysReproduction.
				self assert: investigation alone isNeverReproduction.
				self deny: investigation alone isAlwaysPass.
				self
					assert: (investigation culprits collect: [ :each | each name ] as: Array)
					equals: #( 'TOPlantedTwiceTest>>#testLeavesMark' ).
				self assertEmpty: investigation explanations ]
]

{ #category : 'tests' }
TOPlantedCasesTest >> testVictimThatShouldFail [

	self
		investigate:
		{ ('Planted' -> #( 'TOPlantedExpectedFailureTest>>#testLeavesMark' 'TOPlantedExpectedFailureTest>>#testNeedsAMark' )) }
		checking: [ :investigation |
				self assert: investigation finds: #( 'TOPlantedExpectedFailureTest>>#testLeavesMark' ).
				self
					assert: investigation
					explains: #( 'The variable TOPlantedExpectedFailureTest>>Mark: the value "nil" became "''left by a test''"' ) ]
]
