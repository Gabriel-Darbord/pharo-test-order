"
I test which changes the kinds of TOChange try for what a test asked for, and that each kind says all that a report needs.
"
Class {
	#name : 'TOChangeTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TOChangeTest >> file: aNumber doing: aText [
	"A step on a file in the folder for temporary files that a copy has."

	^ {
		  'time'.
		  aNumber asString.
		  (aText copyReplaceAll: ' ~/' with: ' /tmp/copy-1/temporary files/').
		  ('Lib>>#place{1} 1 1' format: { aNumber }) }
]

{ #category : 'private' }
TOChangeTest >> sightOf: steps [

	| sight |
	sight := TOSight new.
	steps do: [ :each | sight add: (TOStep fields: each) ].
	^ sight
]

{ #category : 'private' }
TOChangeTest >> sightOfEverything [

	| steps |
	steps := #( #( 'time' '1' 'microsecondClockValue' 'A>>#one 1 1' ) #( 'time' '2' 'microsecondClockValue' 'A>>#two 1 1' )
	            #( 'port' '1' '4000' 'A>>#listen 1 1' ) #( 'name' '1' 'pharo.org' 'A>>#ask 1 1' )
	            #( 'hash' '1' '5 6' ) #( 'zone' '1' 'zone' 'A>>#zone 1 1' ) #( 'folder' '1' 'names' 'A>>#list 1 1' )
	            #( 'environment' '1' 'MY_NAME' 'A>>#env 1 1' ) #( 'random' '1' 'seed' 'A>>#dice 1 1' )
	            #( 'wait' '1' 'wait' 'A>>#wait 1 1' ) #( 'send' '1' 'A>>#testVictim 1 1' ) ) , {
		         (self file: 3 doing: 'absent write ~/a.txt').
		         (self file: 4 doing: 'there open:writable: ~/a.txt') }.
	^ (self sightOf: steps)
		  other: (self sightOf: steps);
		  countOf: 'zone' put: 1;
		  countOf: 'folder' put: 1;
		  countOf: 'random' put: 1;
		  countOf: 'name' put: 1;
		  yourself
]

{ #category : 'tests' }
TOChangeTest >> testCollectorKeepsTheMethodsOfItsSteps [

	| change smaller |
	change := TOCollectorChange
		          value: 'full'
		          source: 'send'
		          steps: 'A>>#one 1 1;A>>#two 2 1'
		          names: #( 'A>>#one' 'A>>#two' ).
	smaller := change withKeys: #( 'A>>#two 2 1' ).
	self assert: smaller steps equals: 'A>>#two 2 1'.
	self assert: smaller names equals: #( 'A>>#two' )
]

{ #category : 'tests' }
TOChangeTest >> testControlsSayWhatTheyDo [
	"A report shows a change and its control side by side."

	TOChange kinds do: [ :kind |
			| change |
			change := (kind candidatesFrom: self sightOfEverything) first.
			change control ifNotNil: [ :control | self deny: control description equals: change description ] ]
]

{ #category : 'tests' }
TOChangeTest >> testEachKindHasItsMethod [

	TOChange kinds do: [ :kind |
			| change |
			change := (kind candidatesFrom: self sightOfEverything) first.
			self assert: (TOChangeScript includesSelector: change selector).
			self assert: change fields first equals: kind kind.
			self assert: (change fields allSatisfy: [ :each | each isString ]) ]
]

{ #category : 'tests' }
TOChangeTest >> testEachKindSaysWhatAReportNeeds [

	TOChange kinds do: [ :kind |
			(kind candidatesFrom: self sightOfEverything) do: [ :change |
					{
						change description.
						change howItHappens.
						change sideEffects.
						change repair } do: [ :each |
							self assert: each last equals: $..
							self deny: (each includesSubstring: '{') ] ] ]
]

{ #category : 'tests' }
TOChangeTest >> testFileClockNeedsAFileAfterTheLook [
	"The clock of the files matters only when the test looks at the clock and then writes a file."

	| look write |
	look := #( 'time' '2' 'microsecondClockValue' 'A>>#one 1 1' ).
	write := [ :number | self file: number doing: 'absent write ~/a.txt' ].
	self
		assert: ((TOFileClockChange candidatesFrom: (self sightOf: {
						   look.
						   (write value: 3) })) collect: [ :each | each steps ])
		equals: #( '2' ).
	self assertEmpty: (TOFileClockChange candidatesFrom: (self sightOf: {
					  (write value: 1).
					  look }))
]

{ #category : 'tests' }
TOChangeTest >> testFixedNameInTheTemporaryFolder [
	"Another program can write the file before the test does, and delete it before each later step."

	| steps changes |
	steps := {
		         (self file: 1 doing: 'absent write ~/a.txt').
		         (self file: 2 doing: 'there open:writable: ~/a.txt').
		         (self file: 3 doing: 'there delete ~/a.txt') }.
	changes := TOSharedFileChange candidatesFrom: ((self sightOf: steps)
			            other: (self sightOf: steps);
			            yourself).
	self
		assert: (changes collect: [ :each | each fields allButFirst ] as: Array)
		equals: #( #( 'write' 'time' '1' 'a.txt' ) #( 'remove' 'time' '2' 'a.txt' ) #( 'remove' 'time' '3' 'a.txt' ) )
]

{ #category : 'tests' }
TOChangeTest >> testKindsHaveDifferentNames [

	| names titles |
	names := TOChange kinds collect: [ :each | each kind ].
	titles := TOChange kinds collect: [ :each | each basicNew title ].
	self assert: names asSet size equals: names size.
	self assert: titles asSet size equals: titles size.
	self assertCollection: TOChange allSubclasses hasSameElements: (TOChange kinds copyWith: TOWatch)
]

{ #category : 'tests' }
TOChangeTest >> testLoopIsTriedAtThreeSteps [
	"All its steps are at one place of the code."

	| sight |
	sight := self sightOf: ((1 to: 50) collect: [ :each |
				          {
					          'time'.
					          each asString.
					          'microsecondClockValue'.
					          'A>>#loop 1 1' } ]).
	self assert: ((TONextSecondChange candidatesFrom: sight) collect: [ :each | each steps ]) equals: #( '1' '2' '50' )
]

{ #category : 'tests' }
TOChangeTest >> testMidnightNeedsAStepBefore [

	| sight |
	sight := self sightOf: #( #( 'time' '1' 'microsecondClockValue' 'A>>#one 1 1' ) ).
	self assertEmpty: (TOMidnightChange candidatesFrom: sight)
]

{ #category : 'tests' }
TOChangeTest >> testNameThatIsNewInEachRun [
	"No other program can have this name."

	| sight |
	sight := self sightOf: { (self file: 1 doing: 'absent write ~/f81d4fae.txt') }.
	sight other: (self sightOf: { (self file: 1 doing: 'absent write ~/0a4b77c1.txt') }).
	self assertEmpty: sight temporaryNames.
	self assertEmpty: (TOSharedFileChange candidatesFrom: sight)
]

{ #category : 'tests' }
TOChangeTest >> testOneImageForWhatCopiesShare [

	self assert: (self sightOf: #( #( 'port' '1' '4000' 'A>>#listen 1 1' ) )) needsOneImage.
	self deny: (self sightOf: #( #( 'port' '1' '0' 'A>>#listen 1 1' ) )) needsOneImage.
	self assert: (self sightOf: #( #( 'time' '1' 'absent write /home/me/a.txt' 'A>>#write 1 1' ) )) needsOneImage.
	self assert: (self sightOf: #( #( 'time' '1' 'absent write C:\data\a.txt' 'A>>#write 1 1' ) )) needsOneImage.
	self deny: (self sightOf: { (self file: 1 doing: 'absent write ~/a.txt') }) needsOneImage
]

{ #category : 'tests' }
TOChangeTest >> testTimeLimitOfAWaitForOtherDigits [

	| result |
	result := TOResult
		          outcome: 'failed'
		          exceptionName: 'TestTookTooMuchTime'
		          assertion: ''
		          messageText: ''.
	self deny: ((TOClockDigitsChange value: '6' source: 'time' steps: 'all') canExplain: result)
]

{ #category : 'tests' }
TOChangeTest >> testTimeLimitOfManyCollections [

	| result everywhere |
	result := TOResult
		          outcome: 'failed'
		          exceptionName: 'TestTookTooMuchTime'
		          assertion: ''
		          messageText: ''.
	everywhere := TOCollectorChange value: 'full' source: 'send' steps: 'A>>#one 1 1;A>>#two 1 1'.
	self deny: (everywhere canExplain: result).
	self assert: ((everywhere withKeys: #( 'A>>#one 1 1' )) canExplain: result).
	self assert: ((TOPortChange value: 4000 source: 'port' steps: 'all') canExplain: result)
]

{ #category : 'tests' }
TOChangeTest >> testVariablesThatEveryComputerHas [

	| sight |
	sight := self sightOf: #( #( 'environment' '1' 'PATH' 'A>>#env 1 1' ) #( 'environment' '2' 'MY_NAME' 'A>>#env 2 1' ) ).
	self assert: ((TOVariableChange candidatesFrom: sight) collect: [ :each | each value ]) equals: #( 'MY_NAME' )
]
