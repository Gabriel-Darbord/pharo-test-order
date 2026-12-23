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
	self assert: (investigation hiders collect: [ :each | each key -> (self namesOf: each value) ] as: Array) equals: {
			('before the list' -> #( 'D>>#test7' )).
			('right before the victim' -> #( 'D>>#test7' )) }.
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
	self
		assert: (investigation hiders collect: [ :each | each key -> (self namesOf: each value) ] as: Array)
		equals: { ('right before the victim' -> #( 'A>>#test1' )) }.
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
	"The victim never passes, so no list of tests can be the reason of its failure."

	| investigation |
	investigation := self investigate: [ :names | names ifEmpty: [ #otherFailure ] ifNotEmpty: [ #sameFailure ] ].
	self assert: investigation status equals: #failsAlone
]

{ #category : 'tests' }
TOInvestigationTest >> testVictimPasses [

	self assert: (self investigate: [ :names | #passes ]) status equals: #notReproduced
]
