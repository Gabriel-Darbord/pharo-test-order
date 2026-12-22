"
I search which earlier tests make a test fail. I am the main object of TestOrder.

	investigation := TOInvestigation run: aRun victim: 'MCStWriterTest>>#testMethodDefinition' replayer: aReplayer.
	investigation investigate.
	investigation status.
	investigation culprits

My steps:

1. Establish: replay the whole list up to the victim, and the victim alone, `repeats` times each. Only when the first always fails in the same way and the second never does, there is something to search.
2. Reduce the list: leave out suites, then classes, then tests.
3. Confirm: replay the final list `repeats` times, and also the list without each of its tests in turn.
4. Look for tests that hide the failure: tests of the same suites which, when they run before, make the victim pass.
5. Explain: see TOExplainer.

My `status` tells how the search ended:

- `#found`: `final` is a list that makes the victim fail, and no single test can be left out of it.
- `#notReproduced`: the victim passed in all the replays.
- `#failsAlone`: the victim fails without any other test.
- `#unstable`: the same list gave different results. Time or processes decide, not only the order, and I stop there.
- `#broken`: the runs did not come to the end of the victim.
"
Class {
	#name : 'TOInvestigation',
	#superclass : 'Object',
	#instVars : [
		'run',
		'victim',
		'oracle',
		'repeats',
		'status',
		'whole',
		'alone',
		'final',
		'leftOut',
		'hiders',
		'hiderLimit',
		'explanations',
		'explains',
		'logBlock',
		'snippetFails'
	],
	#category : 'TestOrder-Search',
	#package : 'TestOrder',
	#tag : 'Search'
}

{ #category : 'instance creation' }
TOInvestigation class >> run: aRun victim: aString oracle: anOracle [

	^ self new setRun: aRun victim: aString oracle: anOracle
]

{ #category : 'instance creation' }
TOInvestigation class >> run: aRun victim: aString replayer: aReplayer [

	^ self run: aRun victim: aString oracle: (TOOracle on: aReplayer)
]

{ #category : 'accessing' }
TOInvestigation >> alone [
	"Answer the tally of the victim alone."

	^ alone
]

{ #category : 'accessing' }
TOInvestigation >> brokenReason [
	"Answer why the first broken run broke."

	^ ({
		   whole.
		   alone } detect: [ :each | each isNotNil and: [ each hasBroken ] ]) firstBroken reason
]

{ #category : 'steps' }
TOInvestigation >> checkSnippet [

	self log: 'Running the snippet'.
	snippetFails := oracle doesReproduce: self snippet.
	self log: (snippetFails
			 ifTrue: [ '	it failed in the same way' ]
			 ifFalse: [ '	it did not fail in the same way' ])
]

{ #category : 'searching' }
TOInvestigation >> confirm [

	| order shorter verdicts |
	order := self finalOrder.
	self log: ('Confirming the list, and the list without each of its tests, {1} times each' format: { repeats }).
	shorter := order testsBeforeVictim collect: [ :each | order without: { each } ].
	verdicts := oracle verdictsOfAll: ({ order } , shorter flatCollect: [ :each | Array new: repeats withAll: each ]).
	final := TOTally of: order verdicts: (verdicts first: repeats).
	leftOut := shorter withIndexCollect: [ :each :index |
		           TOTally of: each verdicts: (verdicts copyFrom: index * repeats + 1 to: (index + 1) * repeats) ].
	self log: '	the victim ' , final printString.
	status := (final isAlwaysReproduction and: [ leftOut allSatisfy: [ :each | each isNeverReproduction ] ])
		          ifTrue: [ #found ]
		          ifFalse: [ #unstable ]
]

{ #category : 'accessing' }
TOInvestigation >> culprits [
	"Answer the tests of the final list without which the victim does not fail: all of them but the victim."

	^ final ifNil: [ #(  ) ] ifNotNil: [ self finalOrder testsBeforeVictim ]
]

{ #category : 'searching' }
TOInvestigation >> establish [
	"The run can come from a report without the details of the failure, so the first replay that fails tells which failure is searched."

	| recorded order |
	order := self wholeOrder.
	self log: ('Replaying the whole list, {1} tests, {2} times' format: {
				 order size.
				 repeats }).
	recorded := run resultOf: victim.
	oracle expected: ((recorded isNotNil and: [ recorded isFailure ]) ifTrue: [ recorded ]).
	whole := self tallyOfWhole: order.
	whole firstReproduction ifNotNil: [ :result |
			oracle expected: result.
			whole := whole withVerdictsExpecting: result ].
	self log: '	the victim ' , whole printString.
	self log: ('Replaying the victim alone, {1} times' format: { repeats }).
	alone := self tally: (order keeping: { victim }).
	self log: '	the victim ' , alone printString.
	status := self statusOfStart
]

{ #category : 'searching' }
TOInvestigation >> explain [

	| explainer |
	explainer := (TOExplainer on: oracle)
		             order: self finalOrder;
		             repeats: repeats;
		             logTo: logBlock;
		             yourself.
	explanations := self culprits collect: [ :each | explainer explain: each ]
]

{ #category : 'accessing' }
TOInvestigation >> explains: aBoolean [

	explains := aBoolean
]

{ #category : 'accessing' }
TOInvestigation >> explanations [

	^ explanations
]

{ #category : 'accessing' }
TOInvestigation >> failure [
	"Answer the failure that I reproduce, or what the run says about it, or nil."

	^ oracle expected
]

{ #category : 'accessing' }
TOInvestigation >> final [
	"Answer the tally of the final list, or nil when I did not come to one."

	^ final
]

{ #category : 'accessing' }
TOInvestigation >> finalOrder [

	^ final order
]

{ #category : 'searching' }
TOInvestigation >> findHiders [
	"The tests of the suites that are left are tried before the list, and in the list right before the victim. A test that did not run before the victim can hide the failure too, so the whole run counts."

	| names tests |
	names := self finalOrder suites collect: [ :each | each name ].
	tests := (run order suites select: [ :each | names includes: each name ]) flatCollect: [ :each | each tests ].
	tests := tests copyWithoutAll: self finalOrder tests.
	self log: ('Looking for tests that hide the failure, among {1}' format: { tests size }).
	hiders := (self hidersAmong: tests at: 'before the list' in: [ :some | (run order keeping: some) followedBy: self finalOrder ])
	          , (self hidersAmong: tests at: 'right before the victim' in: [ :some | self finalOrder insertingBeforeVictim: some ]).
	self log: ('	{1} found' format: { hiders size })
]

{ #category : 'testing' }
TOInvestigation >> hasAllHiders [
	"Answer false when I stopped because I had enough."

	^ (hiders collect: [ :each | each key ] as: Bag) valuesAndCounts noneSatisfy: [ :each | each >= hiderLimit ]
]

{ #category : 'accessing' }
TOInvestigation >> hiderLimit: anInteger [
	"I stop to look for tests that hide the failure when I have this many. 0 leaves the step out."

	hiderLimit := anInteger
]

{ #category : 'accessing' }
TOInvestigation >> hiders [
	"Answer, for each test that hides the failure, or each group of them when one is not enough, where it was put and the tests."

	^ hiders
]

{ #category : 'private' }
TOInvestigation >> hidersAmong: tests at: aPlace in: aBlock [

	| left found |
	left := tests.
	found := OrderedCollection new.
	[ found size < hiderLimit and: [ left isNotEmpty and: [ (oracle verdictOf: (aBlock value: left)) isPass ] ] ] whileTrue: [
			| group |
			group := (TOReducer firstOf: [ :candidates |
				          oracle firstOf: (candidates collect: aBlock) suchThat: [ :verdict | verdict isPass ] ]) reduce: left.
			found add: aPlace -> group.
			left := left copyWithoutAll: group ].
	^ found asArray
]

{ #category : 'initialization' }
TOInvestigation >> initialize [

	super initialize.
	repeats := 10.
	hiderLimit := 5.
	hiders := #(  ).
	leftOut := #(  ).
	explanations := #(  ).
	explains := true.
	snippetFails := false.
	logBlock := [ :text |  ]
]

{ #category : 'running' }
TOInvestigation >> investigate [

	self establish.
	status ifNotNil: [ ^ self ].
	self reduce.
	self confirm.
	self isFound ifFalse: [ ^ self ].
	hiderLimit > 0 ifTrue: [ self findHiders ].
	explains ifTrue: [ self explain ].
	self checkSnippet
]

{ #category : 'testing' }
TOInvestigation >> isFound [

	^ status = #found
]

{ #category : 'accessing' }
TOInvestigation >> leftOut [
	"Answer, for each culprit, the tally of the final list without it."

	^ leftOut
]

{ #category : 'private' }
TOInvestigation >> log: aString [

	logBlock value: aString
]

{ #category : 'accessing' }
TOInvestigation >> logTo: aBlock [
	"The block gets a text at each step."

	logBlock := aBlock
]

{ #category : 'accessing' }
TOInvestigation >> oracle [

	^ oracle
]

{ #category : 'searching' }
TOInvestigation >> reduce [

	| order |
	order := self wholeOrder.
	{
		('suites' -> [ :tests | order groupsBySuite: tests ]).
		('classes' -> [ :tests | order groupsByClass: tests ]).
		('tests' -> [ :tests | order groupsByTest: tests ]) } do: [ :level |
			| groups |
			groups := level value value: order testsBeforeVictim.
			self log: ('Reducing {1} {2}' format: {
						 groups size.
						 level key }).
			order := order keeping: (self reduceGroups: groups in: order) , { victim }.
			self log: ('	{1} tests are left' format: { (order size - 1) }) ].
	final := TOTally of: order verdicts: { (oracle verdictOf: order) }
]

{ #category : 'private' }
TOInvestigation >> reduceGroups: groups in: anOrder [
	"Answer the tests that are left."

	| reducer |
	reducer := TOReducer firstOf: [ :candidates |
			           oracle
				           firstOf: (candidates collect: [ :each | anOrder keeping: (each flatCollect: [ :group | group ]) , { victim } ])
				           suchThat: [ :verdict | verdict isReproduction ] ].
	^ (reducer reduce: groups) flatCollect: [ :group | group ]
]

{ #category : 'accessing' }
TOInvestigation >> repeats [

	^ repeats
]

{ #category : 'accessing' }
TOInvestigation >> repeats: anInteger [

	repeats := anInteger
]

{ #category : 'accessing' }
TOInvestigation >> run [

	^ run
]

{ #category : 'initialization' }
TOInvestigation >> setRun: aRun victim: aString oracle: anOracle [

	run := aRun.
	victim := aRun testNamed: aString.
	oracle := anOracle.
	oracle deprecationsAsErrors: run deprecationsAsErrors
]

{ #category : 'accessing' }
TOInvestigation >> snippet [
	"Answer the code that reproduces the failure without me."

	^ (TOSnippet order: self finalOrder)
		  deprecationsAsErrors: run deprecationsAsErrors;
		  yourself
]

{ #category : 'accessing' }
TOInvestigation >> snippetFails [

	^ snippetFails
]

{ #category : 'accessing' }
TOInvestigation >> status [

	^ status
]

{ #category : 'private' }
TOInvestigation >> statusOfStart [
	"Answer nil when there is something to search."

	(whole hasBroken and: [ whole isStable ]) ifTrue: [ ^ #broken ].
	(whole isStable and: [ alone isStable ]) ifFalse: [ ^ #unstable ].
	alone hasBroken ifTrue: [ ^ #broken ].
	alone isAlwaysReproduction ifTrue: [ ^ #failsAlone ].
	whole isAlwaysReproduction ifFalse: [ ^ #notReproduced ].
	^ nil
]

{ #category : 'private' }
TOInvestigation >> tally: anOrder [

	^ TOTally of: anOrder verdicts: (oracle verdictsOf: anOrder times: repeats)
]

{ #category : 'private' }
TOInvestigation >> tallyOfWhole: anOrder [
	"A run that hangs takes all of its time limit, so I stop when the first two runs to end broke."

	| verdicts |
	verdicts := OrderedCollection new.
	oracle
		run: (Array new: repeats withAll: anOrder)
		do: [ :index :verdict | verdicts add: verdict ]
		while: [ verdicts size < 2 or: [ verdicts anySatisfy: [ :each | each isBroken not ] ] ].
	^ TOTally of: anOrder verdicts: verdicts
]

{ #category : 'accessing' }
TOInvestigation >> victim [

	^ victim
]

{ #category : 'accessing' }
TOInvestigation >> whole [
	"Answer the tally of the whole list."

	^ whole
]

{ #category : 'accessing' }
TOInvestigation >> wholeOrder [

	^ run orderUntil: victim
]
