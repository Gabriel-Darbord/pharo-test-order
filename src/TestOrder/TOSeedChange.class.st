"
I give a seed to each generator of random numbers that has none.

	TOSeedChange value: 7 source: 'random' steps: 'all'
"
Class {
	#name : 'TOSeedChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOSeedChange class >> candidatesFrom: aSight [

	^ ((aSight sees: 'random') or: [ aSight sees: 'shared random' ])
		  ifTrue: [ (1 to: 20) collect: [ :each | self value: each source: 'random' steps: 'all' ] ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'accessing' }
TOSeedChange class >> kind [

	^ 'seed'
]

{ #category : 'choosing' }
TOSeedChange class >> quickCandidatesFrom: aSight [

	^ (self candidatesFrom: aSight) in: [ :all | all first: (5 min: all size) ]
]

{ #category : 'describing' }
TOSeedChange >> description [

	^ 'The random numbers start with the seed {1}.' format: { value }
]

{ #category : 'describing' }
TOSeedChange >> howItHappens [

	^ 'A generator without a seed takes one from the clock, so each run has other numbers.'
]

{ #category : 'reducing' }
TOSeedChange >> keysIn: aSight [

	^ #(  )
]

{ #category : 'describing' }
TOSeedChange >> repair [

	^ 'Give the generator a fixed seed, `Random seed: 42`. When the numbers show a fault of the code, keep the seed as a test of its own and repair the code.'
]

{ #category : 'accessing' }
TOSeedChange >> selector [

	^ #seed:during:
]

{ #category : 'describing' }
TOSeedChange >> sideEffects [

	^ 'Nothing else is changed: any seed can come from the clock too.'
]

{ #category : 'describing' }
TOSeedChange >> title [

	^ 'the random numbers'
]
