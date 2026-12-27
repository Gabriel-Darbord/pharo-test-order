"
I search what makes a test fail only sometimes. I change one thing around the test at a time, and look for a change with which the test always ends in the same way, and in another way than without it.

	search := TOCauseSearch
		          test: (TOTest named: 'FooTest>>#testBar')
		          replayer: ((TOReplayer image: 'Pharo.image' asFileReference) workers: 2; yourself).
	search search.
	(TOCauseReport on: search) contents

Each run is in a fresh copy of the image. These are my steps:
- I watch what the test asks for: the clock, files, names of computers and so on. What it does not ask for cannot decide, so I do not change it.
- I run the test without a change, `repeats` times.
- For each kind of change, I run the test once with each candidate. See TOChange class>>kinds.
- When the test ends in another way, I leave out the steps that are not needed, compare with the control of the change, and run it `repeats` times. Only a change that decides each time is a cause.
- I run the code for a stock image as many times.

A test that always fails is treated the other way round: I look for a change that makes it pass.
"
Class {
	#name : 'TOCauseSearch',
	#superclass : 'Object',
	#instVars : [
		'order',
		'replayer',
		'repeats',
		'expected',
		'deprecationsAsErrors',
		'baseline',
		'sight',
		'causes',
		'unstable',
		'trials',
		'status',
		'logBlock',
		'count',
		'changeClasses',
		'lastLog',
		'alike',
		'suspects'
	],
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'instance creation' }
TOCauseSearch class >> order: anOrder replayer: aReplayer [
	"The last test of the order is the one to explain."

	^ self new setOrder: anOrder replayer: aReplayer
]

{ #category : 'instance creation' }
TOCauseSearch class >> run: aRun victim: aString replayer: aReplayer [
	"All the tests that ran before the victim run before it each time."

	| victim result |
	victim := aRun testNamed: aString.
	result := aRun resultOf: victim.
	^ (self order: (aRun orderUntil: victim) replayer: aReplayer)
		  deprecationsAsErrors: aRun deprecationsAsErrors;
		  expected: ((result isNotNil and: [ result isFailure ]) ifTrue: [ result ]);
		  yourself
]

{ #category : 'instance creation' }
TOCauseSearch class >> test: aTest replayer: aReplayer [
	"The test runs alone, in a suite of its own. See TOTest class>>named:."

	^ self order: (TOOrder suites: { (TOSuite named: aTest className tests: { aTest }) }) replayer: aReplayer
]

{ #category : 'accessing' }
TOCauseSearch >> alike [
	"Answer the other tests for which my causes hold too: see isAnsweredBy:sight:."

	^ alike
]

{ #category : 'accessing' }
TOCauseSearch >> baseline [
	"Answer the verdicts of the test without any change."

	^ baseline
]

{ #category : 'searching' }
TOCauseSearch >> causeBehind: aHit among: hits of: aTrial [
	"Answer nil when the change of this hit does not decide each time, or when its control does the same."

	| cause |
	(self isExplainedByWholeControlOf: aHit) ifTrue: [
			aTrial disturbing add: aHit key.
			^ nil ].
	(self isSteady: aHit) ifFalse: [ ^ nil ].
	cause := self causeFrom: aHit key ending: aHit value.
	cause
		hits: hits size;
		tried: aTrial changes size.
	(self isExplainedByControlOf: cause) ifTrue: [
			aTrial disturbing add: aHit key.
			^ nil ].
	((self isSure: cause) and: [ self isMoreThanChance: cause ]) ifFalse: [
			unstable add: cause.
			^ nil ].
	cause := self turned: cause of: aTrial.
	self finish: cause.
	^ cause
]

{ #category : 'searching' }
TOCauseSearch >> causeFrom: aChange ending: aResult [

	| change |
	change := self reduce: aChange ending: aResult.
	self log: ('	{1}' format: { change description }).
	^ TOCause change: change result: aResult
]

{ #category : 'accessing' }
TOCauseSearch >> causes [
	"Answer a TOCause for each change that decides, each time."

	^ causes
]

{ #category : 'accessing' }
TOCauseSearch >> changeClasses [

	^ changeClasses
]

{ #category : 'accessing' }
TOCauseSearch >> changeClasses: aCollection [
	"Try only these kinds of changes: see TOChange class>>kinds."

	changeClasses := aCollection
]

{ #category : 'searching' }
TOCauseSearch >> compare: aCause [
	"Run the test with the change and without it, or with its control when it has one, until the numbers tell: see isMoreThanChance:. When the test ends in another way too seldom, I give up after 300 runs of each side."

	| others |
	others := aCause control ifNil: [ #(  ) ] ifNotNil: [ :control | { control } ].
	aCause comparison: ((aCause controlTally ifNil: [ baseline ]) withVerdictsExpecting: aCause result).
	[
		(self otherEndsIn: aCause tally than: aCause) = 0 and: [
			aCause comparison size < 300 and: [ (self otherEndsIn: aCause comparison than: aCause) < 10 ] ] ] whileTrue: [
			aCause tally: aCause tally , (self tallyUnder: { aCause change } expecting: aCause result).
			aCause comparison: aCause comparison , (self tallyUnder: others expecting: aCause result) ]
]

{ #category : 'searching' }
TOCauseSearch >> confirm: changes sight: aSight [
	"These changes made the test fail in a quick look at many tests: see TOShake. When none of them decides, the test failed by chance while something else changed too, such as the order of a set. So I try all kinds then, and also when the test failed without a change."

	sight := aSight.
	suspects := changes.
	sight needsOneImage ifTrue: [ replayer workers: 1 ].
	self runWithoutChange.
	baseline hasBroken ifTrue: [ ^ self stopAs: #broken ].
	(changes anySatisfy: [ :each | each source = 'send' ]) ifTrue: [ self watchCode ].
	changes ifNotEmpty: [
			| all |
			all := changes flatCollect: [ :each | each changesToConfirmIn: sight ].
			changeClasses do: [ :kind | self try: (all select: [ :each | each class = kind ]) ] ].
	causes ifEmpty: [
			trials removeAll.
			unstable removeAll.
			self watchCode.
			self tryAll ].
	self stopWithCauses
]

{ #category : 'accessing' }
TOCauseSearch >> count [
	"Answer how many copies of the image I ran."

	^ count
]

{ #category : 'accessing' }
TOCauseSearch >> deprecationsAsErrors [
	"Answer whether the runs treat deprecations as errors."

	^ deprecationsAsErrors
]

{ #category : 'accessing' }
TOCauseSearch >> deprecationsAsErrors: aBoolean [

	deprecationsAsErrors := aBoolean
]

{ #category : 'searching' }
TOCauseSearch >> examine: hits of: aTrial [
	"A change of another kind that came before explains this end already. The first hits can be by chance, so I try three of them. The code for a stock image does not fail with each of them, because it does not make the same objects as my own runs."

	| found |
	found := nil.
	(self isExplained: hits first value) ifTrue: [ ^ self ].
	(hits first: (3 min: hits size)) do: [ :hit |
			(self causeBehind: hit among: hits of: aTrial) ifNotNil: [ :cause |
					found ifNil: [ found := cause ].
					(self snippetDecides: cause) ifTrue: [ ^ self take: cause from: aTrial ] ] ].
	found ifNotNil: [ self take: found from: aTrial ]
]

{ #category : 'accessing' }
TOCauseSearch >> expected [
	"Answer the failure that somebody saw, or nil when any failure is of interest."

	^ expected
]

{ #category : 'accessing' }
TOCauseSearch >> expected: aResult [

	expected := aResult
]

{ #category : 'testing' }
TOCauseSearch >> failsAlways [
	"Then I look for a change that makes the test pass."

	^ baseline isNeverPass
]

{ #category : 'searching' }
TOCauseSearch >> failure [
	"Answer how the test failed without a change, or nil."

	^ baseline firstReproduction
]

{ #category : 'searching' }
TOCauseSearch >> finish: aCause [
	"Find the code where the change acts, and run the code for a stock image."

	| steps |
	steps := aCause change chosenStepsIn: sight.
	steps := steps first: (3 min: steps size).
	steps ifNotEmpty: [
			aCause places: ((replayer textsOfSteps: (steps collect: [ :each | each request ])) collect: [ :each | each allButFirst ]) ].
	aCause snippetTally: (self tallyOfSnippet: aCause)
]

{ #category : 'running' }
TOCauseSearch >> firstOf: changes giving: aResult [
	"Answer the index of the first change with which the test ends like this, or 0. They run at the same time, and I stop as soon as the first one is certain."

	| known answer |
	known := Array new: changes size.
	answer := [
	          | first |
	          first := known detectIndex: [ :each | each isNil or: [ self is: each like: aResult ] ] ifNone: [ 0 ].
	          (first = 0 or: [ (known at: first) isNil ])
		          ifTrue: [ 0 ]
		          ifFalse: [ first ] ].
	self
		run: (changes collect: [ :each | { each } ])
		do: [ :index :log | known at: index put: (log verdictExpecting: (aResult isFailure ifTrue: [ aResult ])) ]
		while: [ answer value = 0 ].
	^ answer value
]

{ #category : 'searching' }
TOCauseSearch >> groupsOf: hits [
	"Answer the hits that end in the same way as one group. The way that somebody saw comes first."

	| groups |
	groups := OrderedCollection new.
	hits do: [ :hit |
			(groups
				 detect: [ :each | (TOCause change: hit key result: each first value) isSameResultAs: hit value ]
				 ifNone: [ groups add: OrderedCollection new ]) add: hit ].
	^ (groups select: [ :each | self isExpected: each first value ]) , (groups reject: [ :each | self isExpected: each first value ])
]

{ #category : 'searching' }
TOCauseSearch >> halvesOf: aChange [
	"Answer nothing for a change that acts at one step."

	| keys middle |
	keys := aChange keysIn: sight.
	keys size < 2 ifTrue: [ ^ #(  ) ].
	middle := keys size // 2.
	^ {
		  (aChange withKeys: (keys first: middle)).
		  (aChange withKeys: (keys allButFirst: middle)) }
]

{ #category : 'initialization' }
TOCauseSearch >> initialize [

	super initialize.
	repeats := 10.
	count := 0.
	deprecationsAsErrors := false.
	changeClasses := TOChange kinds.
	causes := OrderedCollection new.
	unstable := OrderedCollection new.
	trials := OrderedCollection new.
	alike := OrderedCollection new.
	logBlock := [ :text |  ]
]

{ #category : 'private' }
TOCauseSearch >> is: aVerdict like: aResult [
	"The verdict was made with this result as the expected failure."

	^ aResult isFailure
		  ifTrue: [ aVerdict isReproduction ]
		  ifFalse: [ aVerdict isPass ]
]

{ #category : 'searching' }
TOCauseSearch >> isAnsweredBy: aSearch sight: aSight [
	"Answer whether the causes of another test hold for mine too. That search is certain about them, so a few runs are enough here: my test must fail each time with the change, and pass each time with its control, or without a change when it has none."

	sight := aSight.
	sight needsOneImage ifTrue: [ replayer workers: 1 ].
	^ aSearch causes allSatisfy: [ :cause |
			  ((self verdictsUnder: (Array new: 2 withAll: { cause change }) expecting: nil) allSatisfy: [ :each |
				   each isReproduction and: [ each result exceptionName = cause result exceptionName ] ]) and: [
					  (self
						   verdictsUnder: (Array new: 2 withAll: (cause change control ifNil: [ #(  ) ] ifNotNil: [ :control | { control } ]))
						   expecting: nil) allSatisfy: [ :each | each isPass ] ] ]
]

{ #category : 'testing' }
TOCauseSearch >> isDisturbed [
	"Answer whether the test ended in another way only because of what a change does itself: with the control of this change it did the same, and no other change decides."

	^ self isFound not and: [ baseline isAlwaysPass and: [ trials anySatisfy: [ :each | each disturbing isNotEmpty ] ] ]
]

{ #category : 'searching' }
TOCauseSearch >> isExpected: aResult [

	^ expected isNil or: [ aResult isSameFailureAs: expected ]
]

{ #category : 'searching' }
TOCauseSearch >> isExplained: aResult [
	"All the changes that make a test pass that always fails are alike."

	^ self failsAlways
		  ifTrue: [ causes isNotEmpty ]
		  ifFalse: [ causes anySatisfy: [ :each | each isSameResultAs: aResult ] ]
]

{ #category : 'searching' }
TOCauseSearch >> isExplainedByControlOf: aCause [
	"One run of the control is enough to refuse a cause, when the test passes each time without a change. When it fails now and then without one, it does so with the control too. Then only a control that never lets it pass refuses the cause here, and isMoreThanChance: compares the two."

	| control tally same |
	control := aCause change control ifNil: [ ^ false ].
	(baseline isAlwaysPass and: [ (self firstOf: { control } giving: aCause result) = 1 ]) ifTrue: [
			self log: '	this is no answer: ' , control description.
			^ true ].
	tally := self tallyUnder: { control } expecting: (aCause result isFailure ifTrue: [ aCause result ]).
	same := tally verdicts count: [ :each | self is: each like: aCause result ].
	aCause control: control tally: tally.
	self log: ('	with its control, the test {1}: {2}' format: {
				 tally.
				 control description }).
	baseline isAlwaysPass ifTrue: [ ^ same > 0 ].
	^ self failsAlways
		  ifTrue: [ same > (repeats // 2) ]
		  ifFalse: [ same = repeats ]
]

{ #category : 'searching' }
TOCauseSearch >> isExplainedByWholeControlOf: aHit [
	"At some of its steps only, a change of the clock lets the test compare two clocks, and how that ends is chance: see TOChange>>mixesWhenReduced. So I ask the control before I leave out steps. When the test fails now and then without a change, one run tells nothing, and the later comparison decides."

	| control |
	(baseline isAlwaysPass and: [ aHit key mixesWhenReduced ]) ifFalse: [ ^ false ].
	control := aHit key control ifNil: [ ^ false ].
	(self firstOf: { control } giving: aHit value) = 1 ifFalse: [ ^ false ].
	self log: '	this is no answer: ' , control description.
	^ true
]

{ #category : 'testing' }
TOCauseSearch >> isFound [

	^ status = #found
]

{ #category : 'private' }
TOCauseSearch >> isHit: aVerdict [
	"The verdict was made without an expected failure."

	^ self failsAlways
		  ifTrue: [ aVerdict isPass ]
		  ifFalse: [ aVerdict isReproduction ]
]

{ #category : 'searching' }
TOCauseSearch >> isMoreThanChance: aCause [
	"A test that fails now and then without a change can fail in all the runs with one by chance: when it fails 9 of 10 times, ten failures in a row are common. So I compare as many runs with the change as without it, and one other end with the change refuses it. When the change does nothing, each other end comes as easily on the one side as on the other. So ten of them, all on the side without the change, come by chance once in a thousand times."

	(baseline isAlwaysPass or: [ self failsAlways ]) ifTrue: [ ^ true ].
	self compare: aCause.
	self log: ('	to exclude chance: with it, the test {1}; without it, the test {2}' format: {
				 aCause tally.
				 aCause comparison }).
	^ (self otherEndsIn: aCause tally than: aCause) = 0 and: [ (self otherEndsIn: aCause comparison than: aCause) >= 10 ]
]

{ #category : 'searching' }
TOCauseSearch >> isSteady: aHit [
	"A test that fails now and then without a change fails with a change that has nothing to do with it too. Some more runs tell most of these apart, before the long search for the smallest change."

	^ baseline isAlwaysPass or: [
			  self failsAlways or: [
					  (self verdictsUnder: (Array new: 4 withAll: { aHit key }) expecting: (aHit value isFailure ifTrue: [ aHit value ]))
						  allSatisfy: [ :each | self is: each like: aHit value ] ] ]
]

{ #category : 'searching' }
TOCauseSearch >> isSure: aCause [

	aCause tally: (self tallyUnder: { aCause change } expecting: (aCause result isFailure ifTrue: [ aCause result ])).
	self log: '	with it, the test ' , aCause tally printString.
	^ aCause tally verdicts allSatisfy: [ :each | self is: each like: aCause result ]
]

{ #category : 'searching' }
TOCauseSearch >> lastLog [
	"Answer the log of the last run. It knows the versions of the image and of the virtual machine."

	^ lastLog
]

{ #category : 'private' }
TOCauseSearch >> log: aString [

	logBlock value: aString
]

{ #category : 'accessing' }
TOCauseSearch >> logTo: aBlock [
	"The block gets a text at each step."

	logBlock := aBlock
]

{ #category : 'accessing' }
TOCauseSearch >> order [
	"Answer the tests that run. The last one is the victim."

	^ order
]

{ #category : 'searching' }
TOCauseSearch >> otherEndsIn: aTally than: aCause [
	"Answer how many of these runs did not end as with the cause."

	^ aTally verdicts count: [ :each | (self is: each like: aCause result) not ]
]

{ #category : 'running' }
TOCauseSearch >> planUnder: changes [

	^ (TOPlan order: order)
		  deprecationsAsErrors: deprecationsAsErrors;
		  under: changes;
		  yourself
]

{ #category : 'searching' }
TOCauseSearch >> reduce: aChange ending: aResult [
	"Leave out the steps that are not needed. The steps are those that the test makes without a change. With one it can make more of them, such as a client that tries again without a network. When all the known steps are not enough, the change keeps all steps."

	| keys least |
	keys := aChange keysIn: sight.
	keys size < 2 ifTrue: [ ^ aChange ].
	least := (TOReducer firstOf: [ :candidates |
		          self firstOf: (candidates collect: [ :each | aChange withKeys: each ]) giving: aResult ]) reduce: keys.
	least size < keys size ifTrue: [ ^ aChange withKeys: least ].
	^ (self firstOf: { (aChange withKeys: keys) } giving: aResult) = 0
		  ifTrue: [ aChange ]
		  ifFalse: [ aChange withKeys: keys ]
]

{ #category : 'accessing' }
TOCauseSearch >> repeats [
	"Answer how many times I run what must be sure."

	^ repeats
]

{ #category : 'accessing' }
TOCauseSearch >> repeats: anInteger [

	anInteger < 1 ifTrue: [ TOError signal: 'A test must run at least once' ].
	repeats := anInteger
]

{ #category : 'searching' }
TOCauseSearch >> run: lists do: aBlock while: aCondition [
	"Each list has the changes of one run. The block gets the index of a list and the log of its run."

	replayer
		run: (lists collect: [ :each | self planUnder: each ])
		do: [ :index :log |
				count := count + 1.
				lastLog := log.
				aBlock value: index value: log ]
		while: aCondition
]

{ #category : 'searching' }
TOCauseSearch >> runWithoutChange [
	"The failure that a test shows now and then without a change is the one to explain."

	self log: ('Running the test without a change, {1} times' format: { repeats }).
	baseline := self tallyUnder: #(  ) expecting: expected.
	self log: '	it ' , baseline printString.
	(expected isNil and: [ baseline isNeverPass not ]) ifTrue: [ expected := baseline firstReproduction ]
]

{ #category : 'searching' }
TOCauseSearch >> search [

	self watch.
	status ifNotNil: [ ^ self ].
	self runWithoutChange.
	baseline hasBroken ifTrue: [ ^ self stopAs: #broken ].
	self watchCode.
	self tryAll.
	self stopWithCauses
]

{ #category : 'initialization' }
TOCauseSearch >> setOrder: anOrder replayer: aReplayer [

	order := anOrder.
	replayer := aReplayer
]

{ #category : 'accessing' }
TOCauseSearch >> sight [
	"Answer what the test asked the world for: see TOSight."

	^ sight
]

{ #category : 'searching' }
TOCauseSearch >> sightUnder: watches [
	"Answer nil when the run did not come to its end."

	| found |
	self run: { watches } do: [ :index :log | found := log isDone ifTrue: [ log sights last ] ] while: [ true ].
	^ found
]

{ #category : 'searching' }
TOCauseSearch >> snippetDecides: aCause [

	^ aCause snippetTally verdicts allSatisfy: [ :each | self is: each like: aCause result ]
]

{ #category : 'searching' }
TOCauseSearch >> snippetOf: aCause [

	^ (TOCauseSnippet order: order)
		  change: aCause change;
		  deprecationsAsErrors: deprecationsAsErrors;
		  expectsPass: aCause result isUnexpectedPass;
		  yourself
]

{ #category : 'accessing' }
TOCauseSearch >> status [
	"Answer #found, #notFound, or #broken when the test did not come to its end without a change."

	^ status
]

{ #category : 'searching' }
TOCauseSearch >> stopAs: aSymbol [

	status := aSymbol
]

{ #category : 'searching' }
TOCauseSearch >> stopWithCauses [

	self stopAs: (causes isEmpty
			 ifTrue: [ #notFound ]
			 ifFalse: [ #found ])
]

{ #category : 'accessing' }
TOCauseSearch >> suspects [
	"Answer the changes that made the test fail in a quick look, or nil when there was none."

	^ suspects
]

{ #category : 'searching' }
TOCauseSearch >> take: aCause from: aTrial [

	unstable removeAllSuchThat: [ :each | each isSameResultAs: aCause result ].
	aTrial cause: aCause.
	causes add: aCause
]

{ #category : 'searching' }
TOCauseSearch >> tallyOfSnippet: aCause [

	| snippet verdicts |
	snippet := self snippetOf: aCause.
	verdicts := Array new: repeats.
	replayer
		run: (Array new: repeats withAll: snippet)
		do: [ :index :log |
				count := count + 1.
				verdicts at: index put: (log verdictExpecting: (aCause result isFailure ifTrue: [ aCause result ])) ]
		while: [ true ].
	^ TOTally of: order verdicts: verdicts
]

{ #category : 'running' }
TOCauseSearch >> tallyUnder: changes expecting: aResult [

	^ TOTally of: order verdicts: (self verdictsUnder: (Array new: repeats withAll: changes) expecting: aResult)
]

{ #category : 'accessing' }
TOCauseSearch >> trials [
	"Answer a TOTrial for each kind of change that I tried."

	^ trials
]

{ #category : 'searching' }
TOCauseSearch >> try: changes [
	"Run the test once with each of the changes, which are of one kind. One change for each way in which the test then ends is enough, and one way that decides is enough too."

	| trial |
	changes ifEmpty: [ ^ self ].
	trial := TOTrial changes: changes.
	trials add: trial.
	self log: ('Trying {1} changes: {2}' format: {
				 changes size.
				 changes first title }).
	self try: changes in: trial.
	self tryPartsOf: trial broken in: trial.
	(self groupsOf: trial hits) do: [ :each |
		trial cause ifNil: [ self examine: each of: trial ] ifNotNil: [ trial others add: each first value ] ]
]

{ #category : 'searching' }
TOCauseSearch >> try: changes in: aTrial [

	(self verdictsUnder: (changes collect: [ :each | { each } ]) expecting: nil) with: changes do: [ :verdict :change |
			(verdict isBroken or: [ verdict isReproduction and: [ (change canExplain: verdict result) not ] ])
				ifTrue: [ aTrial broken add: change ]
				ifFalse: [
						(self isHit: verdict)
							ifTrue: [ aTrial hits add: change -> verdict result ]
							ifFalse: [ verdict isReproduction ifTrue: [ aTrial failing add: change -> verdict result ] ] ] ]
]

{ #category : 'searching' }
TOCauseSearch >> tryAll [

	changeClasses do: [ :each | self try: (each candidatesFrom: sight) ]
]

{ #category : 'searching' }
TOCauseSearch >> tryPartsOf: changes in: aTrial [
	"A change that acts at many steps can stop the image at one of them, and the test then does not end. Or all these steps together take longer than the time limit of the test. So I try each half of its steps, and halves of the halves, until the test ends in another way or one step is left."

	| parts size |
	aTrial hits ifNotEmpty: [ ^ self ].
	parts := changes flatCollect: [ :each | self halvesOf: each ] as: Array.
	parts ifEmpty: [ ^ self ].
	self log: ('	the run did not come to its end in time, so trying {1} parts' format: { parts size }).
	aTrial addChanges: parts.
	size := aTrial broken size.
	self try: parts in: aTrial.
	self tryPartsOf: (aTrial broken allButFirst: size) in: aTrial
]

{ #category : 'searching' }
TOCauseSearch >> turned: aCause of: aTrial [
	"The test always fails here, and passes with this change. On another computer it can pass without a change. So I prefer a change of the same kind with which it fails each time, and keep the other one to show that this kind decides."

	self failsAlways ifFalse: [ ^ aCause ].
	(aTrial failing select: [ :each | each value isSameFailureAs: self failure ]) asArray in: [ :failing |
			(failing first: (2 min: failing size)) do: [ :each |
					| cause |
					cause := TOCause change: each key result: each value.
					(self isSure: cause) ifTrue: [
							^ cause
								  hits: failing size;
								  tried: aCause tried;
								  passing: aCause change tally: aCause tally;
								  yourself ] ] ].
	^ aCause
]

{ #category : 'accessing' }
TOCauseSearch >> unstable [
	"Answer the causes with which the test does not always end in the same way."

	^ unstable
]

{ #category : 'running' }
TOCauseSearch >> verdictsUnder: lists expecting: aResult [

	| verdicts |
	verdicts := Array new: lists size.
	self run: lists do: [ :index :log | verdicts at: index put: (log verdictExpecting: aResult) ] while: [ true ].
	^ verdicts
]

{ #category : 'accessing' }
TOCauseSearch >> victim [

	^ order victim
]

{ #category : 'searching' }
TOCauseSearch >> watch [
	"Two runs, one after the other, tell what the test asks the world for, and which names are the same each time. A test that uses a fixed port, or a file in a place that all copies share, must then run in one copy at a time."

	| sights |
	self log: 'Watching what the test asks for'.
	sights := #( 1 2 ) collect: [ :each | self sightUnder: TOWatch all ].
	(sights includes: nil) ifTrue: [ ^ self stopAs: #broken ].
	sight := sights first.
	sight other: sights second.
	sight needsOneImage ifTrue: [ replayer workers: 1 ]
]

{ #category : 'searching' }
TOCauseSearch >> watchCode [
	"Find the methods that run in the test, and then the messages that they send."

	| methods sends |
	(sight stepsOf: 'send') ifNotEmpty: [ ^ self ].
	methods := self sightUnder: { (TOWatch on: 'method' names: { self victim builderName }) }.
	methods ifNil: [ ^ self ].
	sends := self sightUnder: { (TOWatch on: 'send' names: (methods detailsOf: 'method')) }.
	sends ifNotNil: [ (sends stepsOf: 'send') do: [ :each | sight add: each ] ]
]
