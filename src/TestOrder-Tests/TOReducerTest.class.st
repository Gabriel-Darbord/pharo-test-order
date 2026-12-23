"
I test TOReducer on plain numbers.
"
Class {
	#name : 'TOReducerTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TOReducerTest >> reduce: aCollection while: aBlock [

	^ (TOReducer firstOf: [ :candidates | candidates findFirst: aBlock ]) reduce: aCollection
]

{ #category : 'tests' }
TOReducerTest >> testAllUnitsAreNeeded [

	self assert: (self reduce: (1 to: 9) while: [ :each | each size = 9 ]) asArray equals: #( 1 2 3 4 5 6 7 8 9 )
]

{ #category : 'tests' }
TOReducerTest >> testGivesSeveralCandidatesAtOnce [

	| sizes |
	sizes := OrderedCollection new.
	(TOReducer firstOf: [ :candidates |
			 sizes add: candidates size.
			 candidates findFirst: [ :each | each includesAll: #( 1 8 ) ] ]) reduce: (1 to: 8).
	self assert: sizes max > 1
]

{ #category : 'tests' }
TOReducerTest >> testKeepsTheOrder [

	self assert: (self reduce: #( 9 1 8 2 7 ) while: [ :each | each includesAll: #( 7 8 9 ) ]) asArray equals: #( 9 8 7 )
]

{ #category : 'tests' }
TOReducerTest >> testNoSingleUnitCanBeLeftOut [
	"An even number of units has the property. The answer is not empty and not larger than two."

	| rest |
	rest := self reduce: (1 to: 16) while: [ :each | each isNotEmpty and: [ each size even ] ].
	self assert: rest size equals: 2
]

{ #category : 'tests' }
TOReducerTest >> testOneUnitIsEnough [

	self assert: (self reduce: (1 to: 100) while: [ :each | each includes: 37 ]) asArray equals: #( 37 )
]

{ #category : 'tests' }
TOReducerTest >> testUnitsThatAreFarApart [

	self assert: (self reduce: (1 to: 100) while: [ :each | each includesAll: #( 2 50 99 ) ]) asArray equals: #( 2 50 99 )
]
