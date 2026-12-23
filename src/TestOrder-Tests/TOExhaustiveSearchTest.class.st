"
I compare TestOrder with a plain search that tries every list that can be made by leaving tests out of a small order.

The two must agree on this: the list that TestOrder gives fails, and no list with one test fewer taken from it does. When TestOrder gives no list, the whole order does not fail or the victim fails alone.

The plain search shares nothing with TOReducer. I run it on models, with rules that have no regularity at all, and on the planted cases, in copies of a real image.
"
Class {
	#name : 'TOExhaustiveSearchTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Tests-Images',
	#package : 'TestOrder-Tests',
	#tag : 'Images'
}

{ #category : 'accessing' }
TOExhaustiveSearchTest class >> resources [

	^ { TOPlantedImage }
]

{ #category : 'private' }
TOExhaustiveSearchTest >> checkModel: names by: verdicts [

	| victim order oracle investigation answers |
	victim := 'V>>#testVictim'.
	order := TOOrder suites: {
			         (TOSuite named: 'One' tests: ((names first: names size // 2) collect: [ :each | TOTest named: each ])).
			         (TOSuite
				          named: 'Two'
				          tests: ((names allButFirst: names size // 2) collect: [ :each | TOTest named: each ]) , { (TOTest named: victim) }) }.
	oracle := TOModelOracle rule: [ :list |
			          (verdicts at: list)
				          ifTrue: [ #sameFailure ]
				          ifFalse: [ #passes ] ].
	investigation := TOInvestigation run: (TORun order: order) victim: victim oracle: oracle.
	investigation
		repeats: 1;
		hiderLimit: 0;
		explains: false;
		investigate.
	(verdicts at: names) ifFalse: [
			^ self assert: investigation status equals: ((verdicts at: #(  ))
					   ifTrue: [ #failsAlone ]
					   ifFalse: [ #notReproduced ]) ].
	(verdicts at: #(  )) ifTrue: [ ^ self assert: investigation status equals: #failsAlone ].
	answers := self failingSublistsOf: names by: verdicts.
	self assert: investigation status equals: #found.
	self assert: (answers includes: (investigation culprits collect: [ :each | each name ] as: Array))
]

{ #category : 'accessing' }
TOExhaustiveSearchTest >> defaultTimeLimit [

	^ 30 minutes
]

{ #category : 'private' }
TOExhaustiveSearchTest >> failingSublistsOf: names by: verdicts [
	"Answer the sublists that fail and of which no list with one name fewer fails. The verdicts say which sublists fail."

	^ (self sublistsOf: names) select: [ :list |
		  (verdicts at: list) and: [ list noneSatisfy: [ :name | verdicts at: (list copyWithout: name) ] ] ]
]

{ #category : 'private' }
TOExhaustiveSearchTest >> nameOf: anInteger [
	"Three classes, so the search by classes has something to do."

	^ '{1}>>#test{2}' format: {
			  ('ABC' at: anInteger \\ 3 + 1) asString.
			  anInteger }
]

{ #category : 'accessing' }
TOExhaustiveSearchTest >> plantedLists [
	"Four tests and a victim each."

	^ #( #( 'TOPlantedOneCulpritTest>>#testAddsNumbers' 'TOPlantedOneCulpritTest>>#testLeavesMark'
	        'TOPlantedOneCulpritTest>>#testJoinsStrings' 'TOPlantedOneCulpritTest>>#testReversesArrays'
	        'TOPlantedOneCulpritTest>>#testNeedsNoMark' )
	     #( 'TOPlantedTwoCulpritsTest>>#testLeavesLeft' 'TOPlantedTwoCulpritsTest>>#testAddsNumbers'
	        'TOPlantedTwoCulpritsTest>>#testLeavesRight' 'TOPlantedTwoCulpritsTest>>#testJoinsStrings'
	        'TOPlantedTwoCulpritsTest>>#testNeedsOneSideAtMost' )
	     #( 'TOPlantedOneOfTwoTest>>#testLeavesGlobal' 'TOPlantedOneOfTwoTest>>#testAddsNumbers'
	        'TOPlantedOneOfTwoTest>>#testLeavesGlobalToo' 'TOPlantedOneOfTwoTest>>#testJoinsStrings'
	        'TOPlantedOneOfTwoTest>>#testNeedsNoGlobal' )
	     #( 'TOPlantedHiddenTest>>#testAddsNumbers' 'TOPlantedHiddenTest>>#testCleansMark' 'TOPlantedHiddenTest>>#testLeavesMark'
	        'TOPlantedHiddenTest>>#testJoinsStrings' 'TOPlantedHiddenTest>>#testNeedsNoMark' )
	     #( 'TOPlantedResourceTest>>#testReadsFirstItem' 'TOPlantedResourceTest>>#testAddsItem'
	        'TOPlantedResourceTest>>#testAddsNumbers' 'TOPlantedOneCulpritTest>>#testJoinsStrings'
	        'TOPlantedResourceTest>>#testNeedsOneItem' )
	     #( 'TOPlantedParametrizedTest>>#testLeavesNumber(#number->1)' 'TOPlantedParametrizedTest>>#testNumberIsSmall(#number->2)'
	        'TOPlantedParametrizedTest>>#testLeavesNumber(#number->2)' 'TOPlantedParametrizedTest>>#testLeavesNumber(#number->3)'
	        'TOPlantedParametrizedTest>>#testNeedsNoTwo(#number->1)' )
	     #( 'TOPlantedElsewhereTest>>#testJoinsStrings' 'TOPlantedElsewhereTest>>#testCompilesGreeting'
	        'TOPlantedElsewhereTest>>#testReversesArrays' 'TOPlantedGreeterTest>>#testAddsNumbers'
	        'TOPlantedGreeterTest>>#testGreets' ) )
]

{ #category : 'private' }
TOExhaustiveSearchTest >> sublistsOf: aCollection [
	"Every collection that is left when some elements are taken out, the empty one and the whole one too."

	aCollection ifEmpty: [ ^ { #(  ) } ].
	^ (self sublistsOf: aCollection allButFirst) flatCollect: [ :each |
			  {
				  each.
				  ({ aCollection first } , each) } ]
]

{ #category : 'tests' }
TOExhaustiveSearchTest >> testModelsWithoutAnyRule [
	"The verdict of each sublist is drawn at random, so adding a test can hide the failure, bring it back, and hide it again."

	| random |
	random := Random seed: 20261222.
	500 timesRepeat: [
			| names verdicts |
			names := (1 to: (random nextInteger: 7)) collect: [ :each | self nameOf: each ].
			verdicts := Dictionary new.
			(self sublistsOf: names) do: [ :each | verdicts at: each put: random next < 0.4 ].
			self checkModel: names by: verdicts ]
]

{ #category : 'tests' }
TOExhaustiveSearchTest >> testPlantedCasesInRealImages [
	"Every sublist of each case is replayed in a copy of its own."

	| replayer checked |
	replayer := TOPlantedImage current replayer.
	checked := 0.
	self plantedLists do: [ :names |
			| order verdicts oracle sublists investigation answers |
			order := TOOrder suites: { (TOPlantedImage current suite: 'Planted' of: names) }.
			sublists := self sublistsOf: names allButLast.
			oracle := TOOracle on: replayer.
			verdicts := Dictionary new.
			sublists
				with: (oracle verdictsOfAll: (sublists collect: [ :list |
							  order keeping: (order tests select: [ :test | (list includes: test name) or: [ test == order victim ] ]) ]))
				do: [ :list :verdict | verdicts at: list put: verdict isReproduction ].
			investigation := TOInvestigation run: (TORun order: order) victim: order victim name replayer: replayer.
			investigation
				repeats: 2;
				hiderLimit: 0;
				explains: false;
				investigate.
			answers := self failingSublistsOf: names allButLast by: verdicts.
			self assert: investigation status equals: #found.
			self assert: (answers includes: (investigation culprits collect: [ :each | each name ] as: Array)).
			checked := checked + sublists size ].
	self assert: checked equals: 7 * 16
]
