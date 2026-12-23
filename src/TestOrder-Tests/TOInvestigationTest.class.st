"
I test how TOInvestigation searches and when it stops, with a TOModelOracle.
"
Class {
	#name : 'TOInvestigationTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'asserting' }
TOInvestigationTest >> assert: anInvestigation finds: names [

	self assert: anInvestigation status equals: #found.
	self assert: (self namesOf: anInvestigation culprits) equals: names
]

{ #category : 'private' }
TOInvestigationTest >> investigate: aBlock [

	^ (TOInvestigation run: (TORun order: self order) victim: 'D>>#testVictim' oracle: (TOModelOracle rule: aBlock))
		  repeats: 4;
		  explains: false;
		  investigate;
		  yourself
]

{ #category : 'private' }
TOInvestigationTest >> order [

	^ self orderOf: {
			  ('One' -> #( 'A>>#test1' 'A>>#test2' 'B>>#test3' )).
			  ('Two' -> #( 'C>>#test4' 'C>>#test5' )).
			  ('Three' -> #( 'D>>#test6' 'D>>#testVictim' 'D>>#test7' )) }
]

{ #category : 'private' }
TOInvestigationTest >> placesOf: hiders [

	^ hiders collect: [ :each | each place -> (self namesOf: each tests) ] as: Array
]

{ #category : 'tests' }
TOInvestigationTest >> testAnotherFailureIsNoReproduction [
	"test2 alone makes the victim fail in another way. The search must not follow it."

	self
		assert: (self investigate: [ :names |
					 (names includes: 'C>>#test5')
						 ifTrue: [ #sameFailure ]
						 ifFalse: [
								 (names includes: 'A>>#test2')
									 ifTrue: [ #otherFailure ]
									 ifFalse: [ #passes ] ] ])
		finds: #( 'C>>#test5' )
]

{ #category : 'tests' }
TOInvestigationTest >> testBrokenRunIsNoReproduction [
	"Two tests are left, and without one of them the run breaks. So nothing shows that the victim passes without it."

	| investigation |
	investigation := self investigate: [ :names |
			                 names size = 1
				                 ifTrue: [ #broke ]
				                 ifFalse: [
						                 (names includes: 'C>>#test4')
							                 ifTrue: [ #sameFailure ]
							                 ifFalse: [ #passes ] ] ].
	self assert: investigation culprits size equals: 2.
	self assert: investigation final isAlwaysReproduction.
	self assert: investigation status equals: #notConfirmed
]

{ #category : 'tests' }
TOInvestigationTest >> testBrokenRunsStopEarly [
	"A run that hangs takes all of its time limit, so two are enough."

	| investigation |
	investigation := self investigate: [ :names | names ifEmpty: [ #passes ] ifNotEmpty: [ #broke ] ].
	self assert: investigation status equals: #broken.
	self assert: investigation brokenReason equals: 'the model broke'.
	self assert: investigation whole size equals: 2
]

{ #category : 'tests' }
TOInvestigationTest >> testHiderAfterTheVictimIsFound [
	"test7 did not run before the victim, and hides the failure when it does."

	| investigation |
	investigation := self investigate: [ :names |
			                 ((names includes: 'D>>#test6') and: [ (names includes: 'D>>#test7') not ])
				                 ifTrue: [ #sameFailure ]
				                 ifFalse: [ #passes ] ].
	self assert: investigation finds: #( 'D>>#test6' ).
	self assert: (self placesOf: investigation hiders) equals: {
			('before the list' -> #( 'D>>#test7' )).
			('right before the victim' -> #( 'D>>#test7' )) }.
	investigation hiders do: [ :each | self assert: each tally size equals: 4 ].
	self assert: investigation hasAllHiders
]

{ #category : 'tests' }
TOInvestigationTest >> testHiderInAnotherSuite [
	"Nothing of the suite One is left in the list, and its test1 repairs what test4 breaks."

	| investigation |
	investigation := self investigate: [ :names |
			                 (names lastIndexOf: 'C>>#test4') > (names lastIndexOf: 'A>>#test1')
				                 ifTrue: [ #sameFailure ]
				                 ifFalse: [ #passes ] ].
	self assert: investigation finds: #( 'C>>#test4' ).
	self assert: (self placesOf: investigation hiders) equals: { ('right before the victim' -> #( 'A>>#test1' )) }.
	self assert: investigation hasAllHiders
]

{ #category : 'tests' }
TOInvestigationTest >> testHiderLimit [
	"Any other test hides the failure, so there are more hiders than the limit."

	| investigation |
	investigation := TOInvestigation run: (TORun order: self order) victim: 'D>>#testVictim' oracle: (TOModelOracle rule: [ :names |
				                  ((names includes: 'A>>#test1') and: [ #( 1 6 ) includes: names size ])
					                  ifTrue: [ #sameFailure ]
					                  ifFalse: [ #passes ] ]).
	investigation
		repeats: 1;
		hiderLimit: 1;
		explains: false;
		investigate.
	self assert: investigation finds: #( 'A>>#test1' ).
	self assert: investigation hiders size equals: 2.
	self deny: investigation hasAllHiders
]

{ #category : 'tests' }
TOInvestigationTest >> testHiderThatIsNotStable [
	"With test4 before the list, the victim passes and fails in turn. One run that passes does not show that test4 hides the failure. The run of the search counts too."

	| count investigation |
	count := 0.
	investigation := self investigate: [ :names |
			                 (names includes: 'A>>#test1')
				                 ifFalse: [ #passes ]
				                 ifTrue: [
						                 (names indexOf: 'C>>#test4') = 1
							                 ifFalse: [ #sameFailure ]
							                 ifTrue: [
									                 count := count + 1.
									                 count odd
										                 ifTrue: [ #passes ]
										                 ifFalse: [ #sameFailure ] ] ] ].
	self assert: investigation finds: #( 'A>>#test1' ).
	self assertEmpty: investigation hiders.
	self assert: investigation unstableHiders size equals: 1.
	self assert: (investigation unstableHiders first tests anySatisfy: [ :each | each name = 'C>>#test4' ]).
	self assert: (investigation unstableHiders first tally countOf: #passes) equals: 3
]

{ #category : 'tests' }
TOInvestigationTest >> testHiderThatWasInTheWholeList [
	"The whole list fails each time at first, and later passes. To put test2 back in its place gives the whole list again, so the runs of both steps count."

	| count run investigation tally |
	count := 0.
	run := TORun order: (self orderOf: { ('One' -> #( 'A>>#test1' 'A>>#test2' 'A>>#testVictim' )) }).
	investigation := TOInvestigation run: run victim: 'A>>#testVictim' oracle: (TOModelOracle rule: [ :names |
				                  names = #( 'A>>#test1' 'A>>#test2' ) ifTrue: [ count := count + 1 ].
				                  (names isEmpty or: [
					                   names = #( 'A>>#test2' ) or: [ names size = 2 and: [ names first = 'A>>#test1' and: [ count > 4 ] ] ] ])
					                  ifTrue: [ #passes ]
					                  ifFalse: [ #sameFailure ] ]).
	investigation
		repeats: 4;
		explains: false;
		investigate.
	self assert: investigation finds: #( 'A>>#test1' ).
	self assertEmpty: investigation hiders.
	self assert: (self placesOf: investigation unstableHiders) equals: { ('right before the victim' -> #( 'A>>#test2' )) }.
	tally := investigation unstableHiders first tally.
	self assert: (tally countOf: #sameFailure) equals: 4.
	self assert: (tally countOf: #passes) equals: 5.
	self assert: investigation whole printString equals: tally printString.
	self assert: ((TOReport on: investigation) contents includesSubstring:
			 'the victim failed in the same way 4 of 9 times, passed 5 of 9 times. So the whole list does not always give the same result')
]

{ #category : 'tests' }
TOInvestigationTest >> testHidersThatCannotBeTried [
	"With the tests of the suite One right before the victim, the run breaks: nobody knows whether one of them hides the failure."

	| investigation |
	investigation := self investigate: [ :names |
			                 (names includes: 'C>>#test4')
				                 ifFalse: [ #passes ]
				                 ifTrue: [
						                 (names lastIndexOf: 'A>>#test1') > (names lastIndexOf: 'C>>#test4')
							                 ifTrue: [ #broke ]
							                 ifFalse: [ #sameFailure ] ] ].
	self assert: investigation finds: #( 'C>>#test4' ).
	self assertEmpty: investigation hiders.
	self deny: investigation hasAllHiders
]

{ #category : 'tests' }
TOInvestigationTest >> testOneCulprit [

	| investigation |
	investigation := self investigate: [ :names |
			                 (names includes: 'C>>#test4')
				                 ifTrue: [ #sameFailure ]
				                 ifFalse: [ #passes ] ].
	self assert: investigation finds: #( 'C>>#test4' ).
	self assert: (self namesOf: investigation finalOrder tests) equals: #( 'C>>#test4' 'D>>#testVictim' ).
	self assert: investigation leftOut size equals: 1.
	self assert: investigation leftOut first isAlwaysPass
]

{ #category : 'tests' }
TOInvestigationTest >> testOtherFailureWithoutACulprit [
	"Each of the two tests alone makes the victim fail in another way."

	| investigation |
	investigation := self investigate: [ :names |
			                 | found |
			                 found := names count: [ :each | #( 'A>>#test2' 'C>>#test4' ) includes: each ].
			                 #( #passes #otherFailure #sameFailure ) at: found + 1 ].
	self assert: (self namesOf: investigation culprits) equals: #( 'A>>#test2' 'C>>#test4' ).
	self assert: investigation status equals: #notConfirmed.
	self deny: investigation isFound
]

{ #category : 'tests' }
TOInvestigationTest >> testRepeatsAtLeastOnce [
	"Without a run there is nothing to say about the victim."

	self
		should: [ (TOInvestigation run: (TORun order: self order) victim: 'D>>#testVictim' oracle: TOModelOracle new) repeats: 0 ]
		raise: TOError
]

{ #category : 'tests' }
TOInvestigationTest >> testTheRunTellsWhichFailureIsSearched [
	"The run failed in another way than the replays do."

	| run investigation |
	run := TORun order: self order.
	run resultOf: (run testNamed: 'D>>#testVictim') put: self failure.
	investigation := TOInvestigation
		                 run: run
		                 victim: 'D>>#testVictim'
		                 oracle: (TOModelOracle rule: [ :names | names ifEmpty: [ #passes ] ifNotEmpty: [ #otherFailure ] ]).
	investigation investigate.
	self assert: investigation status equals: #notReproduced
]

{ #category : 'tests' }
TOInvestigationTest >> testTwoCulpritsInTwoSuites [

	self
		assert: (self investigate: [ :names |
					 (names includesAll: #( 'A>>#test2' 'D>>#test6' ))
						 ifTrue: [ #sameFailure ]
						 ifFalse: [ #passes ] ])
		finds: #( 'A>>#test2' 'D>>#test6' )
]

{ #category : 'tests' }
TOInvestigationTest >> testUnstableFromTheStart [

	| last |
	last := #passes.
	self
		assert: (self investigate: [ :names |
					 last := last = #passes
						         ifTrue: [ #sameFailure ]
						         ifFalse: [ #passes ] ]) status
		equals: #unstable
]

{ #category : 'tests' }
TOInvestigationTest >> testUnstableHidersHaveALimit [
	"Each test that is added makes the victim pass and fail in turn. The search must end before it tried them all."

	| count investigation |
	count := 0.
	investigation := TOInvestigation run: (TORun order: self order) victim: 'D>>#testVictim' oracle: (TOModelOracle rule: [ :names |
				                  (names includes: 'A>>#test1')
					                  ifFalse: [ #passes ]
					                  ifTrue: [
							                  (#( 1 6 ) includes: names size)
								                  ifTrue: [ #sameFailure ]
								                  ifFalse: [
										                  count := count + 1.
										                  count odd
											                  ifTrue: [ #passes ]
											                  ifFalse: [ #sameFailure ] ] ] ]).
	investigation
		repeats: 2;
		hiderLimit: 1;
		explains: false;
		investigate.
	self assert: investigation finds: #( 'A>>#test1' ).
	self assertEmpty: investigation hiders.
	self assert: investigation unstableHiders size equals: 2.
	self deny: investigation hasAllHiders
]

{ #category : 'tests' }
TOInvestigationTest >> testUnstableShortList [
	"The whole list always fails, but the culprit alone only now and then. The search sees the first run of each list, and the repeated runs show the truth."

	| short investigation |
	short := 0.
	investigation := self investigate: [ :names |
			                 ((names includes: 'C>>#test4') and: [
					                  names size > 1 or: [
							                  short := short + 1.
							                  short odd ] ])
				                 ifTrue: [ #sameFailure ]
				                 ifFalse: [ #passes ] ].
	self assert: investigation status equals: #unstable.
	self deny: investigation isFound
]

{ #category : 'tests' }
TOInvestigationTest >> testUnstableWithoutACulprit [
	"The list always fails, and without its culprit the runs pass and break in turn."

	| count |
	count := 0.
	self
		assert: (self investigate: [ :names |
					 (names includesAll: #( 'A>>#test2' 'C>>#test4' ))
						 ifTrue: [ #sameFailure ]
						 ifFalse: [
								 count := count + 1.
								 (names isEmpty or: [ count odd ])
									 ifTrue: [ #passes ]
									 ifFalse: [ #broke ] ] ]) status
		equals: #unstable
]

{ #category : 'tests' }
TOInvestigationTest >> testVictimFailsAlone [

	| investigation |
	investigation := self investigate: [ :names | #sameFailure ].
	self assert: investigation status equals: #failsAlone.
	self assert: investigation oracle count equals: 8
]

{ #category : 'tests' }
TOInvestigationTest >> testVictimFailsAloneInAnotherWay [
	"Any other test changes how the victim fails, and it never passes. So nothing shows that the test in the list is needed."

	| investigation |
	investigation := self investigate: [ :names | names ifEmpty: [ #otherFailure ] ifNotEmpty: [ #sameFailure ] ].
	self assert: investigation status equals: #notConfirmed.
	self assert: investigation culprits size equals: 1
]

{ #category : 'tests' }
TOInvestigationTest >> testVictimFailsInAnotherWayWithoutTheOthers [
	"test1 repairs what makes the victim fail alone, and test4 breaks it in the way of the run."

	| investigation |
	investigation := self investigate: [ :names |
			                 (names includes: 'A>>#test1')
				                 ifFalse: [ #otherFailure ]
				                 ifTrue: [
						                 (names includes: 'C>>#test4')
							                 ifTrue: [ #sameFailure ]
							                 ifFalse: [ #passes ] ] ].
	self assert: investigation status equals: #notConfirmed.
	self assert: (self namesOf: investigation culprits) equals: #( 'A>>#test1' 'C>>#test4' ).
	self deny: investigation leftOut first isAlwaysPass.
	self assert: investigation leftOut second isAlwaysPass
]

{ #category : 'tests' }
TOInvestigationTest >> testVictimPasses [

	self assert: (self investigate: [ :names | #passes ]) status equals: #notReproduced
]
