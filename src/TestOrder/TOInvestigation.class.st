"
I search which earlier tests make a test fail. TOCauseSearch does the same for what is around a test.

	investigation := TOInvestigation run: aRun victim: 'MCStWriterTest>>#testMethodDefinition' replayer: aReplayer.
	investigation investigate.
	investigation status.
	investigation culprits

My steps:

1. Establish: replay the whole list up to the victim, and the victim alone, `repeats` times each. When the first always fails in the same way and the second never does, there is something to search.
2. Reduce the list: leave out suites, then classes, then tests.
3. Confirm: replay the final list `repeats` times, and also the list without each of its tests in turn.
4. Look for tests that hide the failure: tests of the run which, when they run before, make the victim pass. Replay each answer `repeats` times.
5. Explain: see TOExplainer.

The same list can run in several steps. When its results are not the same in all of them, the list is not stable, and my tallies count all of its runs.

My `status` tells how the search ended:

- `#found`: `final` is a list that makes the victim fail, and without any single one of its tests the victim passes.
- `#notConfirmed`: `final` always makes the victim fail, but without one of its tests the victim does not pass: it fails in another way, or the run breaks. So nothing shows that this test is a culprit. A victim that alone fails in another way often ends here.
- `#notReproduced`: the whole list does not make the victim fail in the way of the run. It passed, or it failed in another way: see `whole`.
- `#failsAlone`: the victim fails in the same way without any other test: see `alone`.
- `#unstable`: the same list gave different results. Time or processes decide, not only the order, and I stop there. See TOCauseSearch.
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
		'snippetFails',
		'unjudged',
		'unstableHiders'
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
	final := self tallyOf: order verdicts: (verdicts first: repeats).
	leftOut := shorter withIndexCollect: [ :each :index |
		           self tallyOf: each verdicts: ((verdicts allButFirst: index * repeats) first: repeats) ].
	self log: '	the victim ' , final printString.
	self recount.
	status := self statusOfConfirmation.
	self isFound ifFalse: [ self log: '	the list is not confirmed' ]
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
	"The tests of each suite of the run are tried before the list, and in the list right before the victim. A test that did not run before the victim can hide the failure too, so the whole run counts."

	| tests groups found |
	tests := run order tests copyWithoutAll: self finalOrder tests.
	groups := run order groupsBySuite: tests.
	self log: ('Looking for tests that hide the failure, among {1} in {2} suites' format: {
				 tests size.
				 groups size }).
	found := (self hidersAmong: groups at: 'before the list' in: [ :some | (run order keeping: some) followedBy: self finalOrder ])
	         , (self
			          hidersAmong: groups
			          at: 'right before the victim'
			          in: [ :some | self finalOrder insertingBeforeVictim: some from: run order ]).
	hiders := found select: [ :each | each isStable ].
	unstableHiders := found reject: [ :each | each isStable ].
	self recount.
	self log: ('	{1} found' format: { hiders size }).
	unstableHiders ifNotEmpty: [ :some | self log: ('	{1} left out, because the victim did not always pass' format: { some size }) ]
]

{ #category : 'testing' }
TOInvestigation >> hasAllHiders [
	"Answer false when I stopped because I had enough, or when some tests could not be judged."

	^ unjudged isEmpty and: [
		  (hiders , unstableHiders groupedBy: [ :each | each place ]) noneSatisfy: [ :found | self isEnough: found ] ]
]

{ #category : 'accessing' }
TOInvestigation >> hiderLimit: anInteger [
	"I stop to look for tests that hide the failure when I have this many. 0 leaves the step out."

	hiderLimit := anInteger
]

{ #category : 'accessing' }
TOInvestigation >> hiders [
	"Answer a TOHider for each test that hides the failure, or for each group of them when one is not enough. With them the victim passed each time."

	^ hiders
]

{ #category : 'private' }
TOInvestigation >> hidersAmong: groups at: aPlace in: aBlock [
	"Each group is tried apart from the others. The verdicts on the groups before the first one that hides the failure are known then, so those groups are done."

	| left found |
	left := groups asArray.
	found := OrderedCollection new.
	[ left isEmpty or: [ self isEnough: found ] ] whileFalse: [
			| index done |
			index := oracle firstOf: (left collect: aBlock) suchThat: [ :verdict | verdict isPass ].
			done := index = 0
				        ifTrue: [ left ]
				        ifFalse: [ left first: index - 1 ].
			self noteUnjudged: (done reject: [ :each | (oracle verdictOf: (aBlock value: each)) isReproduction ]) at: aPlace.
			left := left allButFirst: done size.
			left ifNotEmpty: [
					| group |
					group := self hidersIn: left first in: aBlock.
					found add: (TOHider tests: group at: aPlace tally: (self tally: (aBlock value: group))).
					left := { (left first copyWithoutAll: group) } , left allButFirst reject: [ :each | each isEmpty ] ] ].
	^ found asArray
]

{ #category : 'private' }
TOInvestigation >> hidersIn: tests in: aBlock [
	"Answer the ones that are enough to hide the failure."

	^ (TOReducer firstOf: [ :candidates | oracle firstOf: (candidates collect: aBlock) suchThat: [ :verdict | verdict isPass ] ])
		  reduce: tests
]

{ #category : 'initialization' }
TOInvestigation >> initialize [

	super initialize.
	repeats := 10.
	hiderLimit := 5.
	hiders := #(  ).
	unstableHiders := #(  ).
	unjudged := OrderedCollection new.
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

{ #category : 'private' }
TOInvestigation >> isEnough: found [
	"The unstable ones have a limit of their own, or a victim that sometimes passes by itself would keep me busy with each of the tests."

	| stable |
	stable := found count: [ :each | each isStable ].
	^ stable >= hiderLimit or: [ found size - stable >= hiderLimit ]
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

{ #category : 'private' }
TOInvestigation >> noteUnjudged: groups at: aPlace [

	unjudged addAll:
		(groups collect: [ :group | aPlace -> (run order suites detect: [ :each | each tests identityIncludes: group first ]) name ])
]

{ #category : 'accessing' }
TOInvestigation >> oracle [

	^ oracle
]

{ #category : 'private' }
TOInvestigation >> recount [
	"A later step can run the whole list or the victim alone again."

	whole := self tallyOf: whole order verdicts: whole verdicts.
	alone := self tallyOf: alone order verdicts: alone verdicts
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

	anInteger < 1 ifTrue: [ TOError signal: 'A list must be replayed at least once' ].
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
		  expectsPass: (oracle expected isNotNil and: [ oracle expected isUnexpectedPass ]);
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
TOInvestigation >> statusOfConfirmation [
	"Only a victim that passes without a test shows that this test is needed. A run that breaks, or another failure, shows nothing. The victim alone did not fail in this way before, so an empty list that makes it fail is unstable."

	(final isAlwaysReproduction and: [ leftOut isNotEmpty ]) ifFalse: [ ^ #unstable ].
	(leftOut allSatisfy: [ :each | each isAlwaysPass ]) ifTrue: [ ^ #found ].
	^ (leftOut allSatisfy: [ :each | each isStable and: [ each isNeverReproduction ] ])
		  ifTrue: [ #notConfirmed ]
		  ifFalse: [ #unstable ]
]

{ #category : 'private' }
TOInvestigation >> statusOfStart [
	"Answer nil when there is something to search. A victim that alone fails in another way can still pass after some tests, so this does not end the search."

	(whole hasBroken and: [ whole isStable ]) ifTrue: [ ^ #broken ].
	(whole isStable and: [ alone isStable ]) ifFalse: [ ^ #unstable ].
	alone hasBroken ifTrue: [ ^ #broken ].
	alone isAlwaysReproduction ifTrue: [ ^ #failsAlone ].
	^ whole isAlwaysReproduction
		  ifTrue: [ nil ]
		  ifFalse: [ #notReproduced ]
]

{ #category : 'private' }
TOInvestigation >> tally: anOrder [

	^ self tallyOf: anOrder verdicts: (oracle verdictsOf: anOrder times: repeats)
]

{ #category : 'private' }
TOInvestigation >> tallyOf: anOrder verdicts: verdicts [
	"The verdicts are those of the runs that were just repeated. The same tests can have run in the same order in an earlier step. When one of those runs ended in another way, they all count."

	| all |
	all := TOTally of: anOrder verdicts: (oracle allVerdictsOf: anOrder).
	^ all isStable
		  ifTrue: [ TOTally of: anOrder verdicts: verdicts ]
		  ifFalse: [ all ]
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
TOInvestigation >> unjudged [
	"Answer where the tests of a suite were put, and the name of the suite, when they neither hid the failure nor left it as it was: the run broke, or the victim failed in another way. One of them can still hide the failure."

	^ unjudged
]

{ #category : 'accessing' }
TOInvestigation >> unstableHiders [
	"Answer a TOHider for each test, or group of tests, with which the victim passed at first, but not each time that this was tried again."

	^ unstableHiders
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
