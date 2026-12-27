"
I test the steps of TOCauseSearch with a TOModelReplayer: what it tries, what it leaves out, and what it refuses.
"
Class {
	#name : 'TOCauseSearchTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TOCauseSearchTest >> clockSteps [
	"Three looks at the clock, at three places."

	^ #( #( 'time' '1' 'microsecondClockValue' 'A>>#one 1 1' ) #( 'time' '2' 'microsecondClockValue' 'A>>#two 1 1' )
	     #( 'time' '3' 'microsecondClockValue' 'A>>#three 1 1' ) )
]

{ #category : 'private' }
TOCauseSearchTest >> collectorSteps [

	^ #( #( 'method' '1' 'A>>#testVictim' ) #( 'send' '1' 'A>>#testVictim 1 1' ) #( 'send' '2' 'A>>#testVictim 2 1' )
	     #( 'send' '3' 'A>>#testVictim 3 1' ) )
]

{ #category : 'private' }
TOCauseSearchTest >> collects: aKey in: changes [

	^ changes anySatisfy: [ :each |
			  each kind = 'collector' and: [
				  each value ~= 'control' and: [ each steps = 'all' or: [ (each steps splitOn: $;) includes: aKey ] ] ] ]
]

{ #category : 'private' }
TOCauseSearchTest >> has: aKind in: changes [
	"The control of a change is of the same kind, and must not count."

	^ changes anySatisfy: [ :each | each kind = aKind and: [ each value ~= 'control' ] ]
]

{ #category : 'private' }
TOCauseSearchTest >> portSteps [
	"The change of a port has no control."

	^ #( #( 'port' '1' '4000' 'A>>#listen 1 1' ) )
]

{ #category : 'private' }
TOCauseSearchTest >> searchSteps: fields rule: aBlock [
	"The rule gets only the changes, because there is only one test."

	| search |
	search := TOCauseSearch
		          test: (TOTest named: 'A>>#testVictim')
		          replayer: (TOModelReplayer steps: fields rule: [ :name :changes | aBlock value: changes ]).
	search
		repeats: 3;
		search.
	^ search
]

{ #category : 'tests' }
TOCauseSearchTest >> testAlwaysFailing [
	"The test passes when the clock has some zeros at its end, and fails in its usual way with fewer of them. The second is what the report shows."

	| search cause |
	search := self searchSteps: self clockSteps rule: [ :changes |
			          (changes anySatisfy: [ :each | each kind = 'digits' and: [ each value = '4' ] ])
				          ifTrue: [ #passed ]
				          ifFalse: [ #failed ] ].
	self assert: search isFound.
	self assert: search failsAlways.
	cause := search causes first.
	self assert: cause change value equals: '1'.
	self assert: cause result isFailure.
	self assert: cause passing value equals: '4'.
	self assert: cause passingTally printString equals: 'passed 3 of 3 times'
]

{ #category : 'tests' }
TOCauseSearchTest >> testBroken [

	| search |
	search := self searchSteps: #(  ) rule: [ :changes | #broke ].
	self assert: search status equals: #broken.
	self assertEmpty: search trials
]

{ #category : 'tests' }
TOCauseSearchTest >> testCauseOfATestThatFailsOften [
	"The test fails 7 of 10 times without a change, and each time with the right one. That is found, with as many runs without it as with it."

	| random search cause others |
	random := Random seed: 7.
	search := self searchSteps: self portSteps rule: [ :changes |
			          ((self has: 'port' in: changes) or: [ (random nextInteger: 10) <= 7 ])
				          ifTrue: [ #failed ]
				          ifFalse: [ #passed ] ].
	self assert: search isFound.
	cause := search causes first.
	self assert: cause change kind equals: 'port'.
	self assert: cause tally isAlwaysReproduction.
	self assert: cause comparison size equals: cause tally size.
	others := cause comparison countOf: #passes.
	self assert: others >= 10.
	self
		assertCollection: (TOCauseReport on: search) contents lines
		includesAll: { ('- To exclude chance: In as many runs without a change, the test ' , cause comparison printString) }
]

{ #category : 'tests' }
TOCauseSearchTest >> testChanceIsNoCause [
	"The test fails 9 of 10 times, whatever changes. Several failures in a row are common then, and more so with only three runs."

	1 to: 30 do: [ :seed |
			| random search |
			random := Random seed: seed.
			search := self searchSteps: self clockSteps rule: [ :changes |
					          (random nextInteger: 10) = 1
						          ifTrue: [ #passed ]
						          ifFalse: [ #failed ] ].
			search failsAlways ifFalse: [ self assertEmpty: search causes ] ]
]

{ #category : 'tests' }
TOCauseSearchTest >> testChangeThatDoesNotDecide [
	"Each second run with the change passes."

	| count search |
	count := 0.
	search := self searchSteps: self clockSteps rule: [ :changes |
			          ((self has: 'digits' in: changes) and: [ (count := count + 1) odd ])
				          ifTrue: [ #failed ]
				          ifFalse: [ #passed ] ].
	self assert: search status equals: #notFound.
	self assertEmpty: search causes.
	self denyEmpty: search unstable
]

{ #category : 'tests' }
TOCauseSearchTest >> testChangeThatLeadsToMoreSteps [
	"With the change, the test looks at the clock a fourth time. So the three steps that it makes without the change are not enough."

	| search |
	search := self searchSteps: self clockSteps rule: [ :changes |
			          (changes anySatisfy: [ :each | each kind = 'digits' and: [ each steps = 'all' ] ])
				          ifTrue: [ #failed ]
				          ifFalse: [ #passed ] ].
	self assert: search isFound.
	self assert: search causes first change steps equals: 'all'
]

{ #category : 'tests' }
TOCauseSearchTest >> testCollectorAtTwoPlaces [
	"Only the methods of the steps that are left stay in the change."

	| search change |
	search := self searchSteps: self collectorSteps rule: [ :changes |
			          (changes anySatisfy: [ :each |
					           each kind = 'collector' and: [
							           each value = 'full' and: [
								           #( 'A>>#testVictim 1 1' 'A>>#testVictim 3 1' ) allSatisfy: [ :key | (each steps splitOn: $;) includes: key ] ] ] ])
				          ifTrue: [ #failed ]
				          ifFalse: [ #passed ] ].
	self assert: search isFound.
	change := search causes first change.
	self assert: change steps equals: 'A>>#testVictim 1 1;A>>#testVictim 3 1'.
	self assert: change names equals: #( 'A>>#testVictim' )
]

{ #category : 'tests' }
TOCauseSearchTest >> testCollectorThatOnlyStopsTheImage [
	"The report names the step."

	| search |
	search := self searchSteps: self collectorSteps rule: [ :changes |
			          (self collects: 'A>>#testVictim 2 1' in: changes)
				          ifTrue: [ #broke ]
				          ifFalse: [ #passed ] ].
	self assert: search status equals: #notFound.
	self assert: search trials first broken last steps equals: 'A>>#testVictim 2 1'.
	self assert:
		((TOCauseReport on: search) contents includesSubstring: 'the last time with a change at the step `A>>#testVictim 2 1`')
]

{ #category : 'tests' }
TOCauseSearchTest >> testCollectorThatStopsTheImage [
	"The collector stops the image at the first step, and makes the test fail at the third one."

	| search |
	search := self searchSteps: self collectorSteps rule: [ :changes |
			          (self collects: 'A>>#testVictim 1 1' in: changes)
				          ifTrue: [ #broke ]
				          ifFalse: [
						          (self collects: 'A>>#testVictim 3 1' in: changes)
							          ifTrue: [ #failed ]
							          ifFalse: [ #passed ] ] ].
	self assert: search isFound.
	self assert: search causes first change steps equals: 'A>>#testVictim 3 1'
]

{ #category : 'tests' }
TOCauseSearchTest >> testCollectorThatTakesTooLong [
	"With the garbage collector at three places, the test reaches the time limit of SUnit. That is my own work, and says nothing about the test."

	| search |
	search := self searchSteps: self collectorSteps rule: [ :changes |
			          (self collects: 'A>>#testVictim 1 1' in: changes) & (self collects: 'A>>#testVictim 2 1' in: changes)
				          ifTrue: [ #tookTooLong ]
				          ifFalse: [ #passed ] ].
	self assert: search status equals: #notFound.
	search := self searchSteps: self collectorSteps rule: [ :changes |
			          (self collects: 'A>>#testVictim 1 1' in: changes)
				          ifTrue: [
						          (self collects: 'A>>#testVictim 2 1' in: changes)
							          ifTrue: [ #tookTooLong ]
							          ifFalse: [ #failed ] ]
				          ifFalse: [ #passed ] ].
	self assert: search causes first change steps equals: 'A>>#testVictim 1 1'
]

{ #category : 'tests' }
TOCauseSearchTest >> testControlIsAskedBeforeStepsAreLeftOut [
	"The test measures a time. When all the looks at the clock change, it fails with the control too. When only some of them change, the test compares two clocks, and passes with the control by chance."

	| search |
	search := self searchSteps: self clockSteps rule: [ :changes |
			          (changes anySatisfy: [ :each |
				           each kind = 'digits' and: [ each value = '6' or: [ each value = '6 142857' and: [ each steps = 'all' ] ] ] ])
				          ifTrue: [ #failed ]
				          ifFalse: [ #passed ] ].
	self assert: search status equals: #notFound.
	self assertEmpty: search unstable.
	self assert: search isDisturbed
]

{ #category : 'tests' }
TOCauseSearchTest >> testControlRefusesAChange [
	"A wait alone makes the test fail too. So the end of the second is no answer."

	| search |
	search := self searchSteps: self clockSteps rule: [ :changes |
			          (changes anySatisfy: [ :each | each kind = 'second' ])
				          ifTrue: [ #failed ]
				          ifFalse: [ #passed ] ].
	self assert: search status equals: #notFound.
	self assert: (search trials detect: [ :each | each changeClass = TONextSecondChange ]) disturbing size equals: 3
]

{ #category : 'tests' }
TOCauseSearchTest >> testFailureThatSomebodySaw [
	"The first change of this kind leads to another failure than the one to explain."

	| search |
	search := TOCauseSearch
		          test: (TOTest named: 'A>>#testVictim')
		          replayer: (TOModelReplayer steps: self clockSteps rule: [ :name :changes |
					           (self has: 'digits' in: changes)
						           ifFalse: [ #passed ]
						           ifTrue: [
								           changes first value = '1'
									           ifTrue: [ #otherFailure ]
									           ifFalse: [ #failed ] ] ]).
	search
		repeats: 3;
		expected: (TOResult
				 outcome: 'failed'
				 exceptionName: 'TestFailure'
				 assertion: 'the assertion'
				 messageText: 'the text');
		search.
	self assert: search causes size equals: 1.
	self assert: search causes first change value equals: '2'.
	self assert: (search trials detect: [ :each | each changeClass = TOClockDigitsChange ]) others size equals: 1
]

{ #category : 'tests' }
TOCauseSearchTest >> testNothingFound [

	| search |
	search := self searchSteps: self clockSteps rule: [ :changes | #passed ].
	self assert: search status equals: #notFound.
	self assert: search baseline printString equals: 'passed 3 of 3 times'.
	self assertEmpty: search unstable
]

{ #category : 'tests' }
TOCauseSearchTest >> testOneStepDecides [

	| search cause |
	search := self searchSteps: self clockSteps rule: [ :changes |
			          (changes anySatisfy: [ :each | each kind = 'second' and: [ each value ~= 'control' and: [ each steps = '2' ] ] ])
				          ifTrue: [ #failed ]
				          ifFalse: [ #passed ] ].
	self assert: search isFound.
	self assert: search causes size equals: 1.
	cause := search causes first.
	self assert: cause change printString equals: 'second time 2'.
	self assert: cause tally printString equals: 'failed in the same way 3 of 3 times'.
	self assert: cause controlTally printString equals: 'passed 3 of 3 times'.
	self assert: cause places equals: #( #( 'text of A>>#two 1 1' ) ).
	self assert: (search snippetDecides: cause)
]

{ #category : 'tests' }
TOCauseSearchTest >> testOnlyWhatIsSeenIsChanged [
	"The test does not look at the clock, and opens no file."

	| search |
	search := self searchSteps: #( #( 'port' '1' '4000' 'A>>#listen 1 1' ) ) rule: [ :changes | #passed ].
	self assert: (search trials collect: [ :each | each changeClass ] as: Array) equals: { TOPortChange }
]

{ #category : 'tests' }
TOCauseSearchTest >> testTestThatPassesTooSeldom [
	"It passes once in 40 runs without a change. The change can be the cause, but 300 runs cannot tell this from chance."

	| count search |
	count := 0.
	search := self searchSteps: self portSteps rule: [ :changes |
			          ((self has: 'port' in: changes) or: [
				           (changes anySatisfy: [ :each | each kind = 'watch' ]) or: [ (count := count + 1) \\ 40 ~= 1 ] ])
				          ifTrue: [ #failed ]
				          ifFalse: [ #passed ] ].
	self assert: search status equals: #notFound.
	self assert: search unstable size equals: 1.
	self assert: search unstable first comparison size equals: 300.
	self assert: ((TOCauseReport on: search) contents includesSubstring:
			 'failed in the same way 300 of 300 times. In as many runs without a change, the test failed in the same way 292 of 300 times')
]

{ #category : 'tests' }
TOCauseSearchTest >> testTestsBeforeStayInTheRun [

	| order run replayer search |
	order := self orderOf: { ('One' -> #( 'A>>#testFirst' 'A>>#testVictim' 'A>>#testAfter' )) }.
	run := TORun order: order.
	replayer := TOModelReplayer steps: self clockSteps rule: [ :name :changes | #passed ].
	search := TOCauseSearch run: run victim: 'A>>#testVictim' replayer: replayer.
	search
		repeats: 1;
		search.
	replayer plans do: [ :each | self assert: (self namesOf: each order tests) equals: #( 'A>>#testFirst' 'A>>#testVictim' ) ]
]

{ #category : 'tests' }
TOCauseSearchTest >> testTwoFailuresHaveTwoCauses [

	| search |
	search := self searchSteps: self clockSteps rule: [ :changes |
			          (self has: 'digits' in: changes)
				          ifTrue: [ #otherFailure ]
				          ifFalse: [
						          (changes anySatisfy: [ :each | each kind = 'midnight' and: [ each value substrings size = 3 ] ])
							          ifTrue: [ #failed ]
							          ifFalse: [ #passed ] ] ].
	self assert: (search causes collect: [ :each | each change kind ] as: Array) equals: #( 'digits' 'midnight' )
]
