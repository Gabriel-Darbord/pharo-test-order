"
I am a set of planted cases: culprits that change something far inside the value of a class variable. The value itself stays the same object.

- testChangesTheChain changes the end of a chain of five associations, in the class variable Chain. Its victim is testChainIsAsItWas.
- testChangesTheTable changes one value in a dictionary of 3000 numbers, in the class variable Table. Its victim is testTableIsAsItWas.
- testChangesTheList changes the element 250 of a list of 300, in the class variable List. Its victim is testListIsAsItWas.
- testChangesTheLetters changes the letter 350 of a text of 400, in the class variable Letters. Its victim is testLettersAreAsTheyWere.
- testExchangesTwoDrawers exchanges two values in a dictionary of 3000 lists, in the class variable Drawers. No list changes. Its victim is testDrawersAreInTheirPlaces.
- testChangesAMode puts a string in the place of a symbol with the same letters, in a dictionary of 3000 symbols, in the class variable Modes. Its victim is testModesAreSymbols.
- The right answer names the variable, although a short text of its value does not show the change.

My victims fail in some orders, and must: I show what TestOrder finds. Do not repair me.

"
Class {
	#name : 'TOPlantedDeepTest',
	#superclass : 'TestCase',
	#classVars : [
		'Chain',
		'Drawers',
		'Letters',
		'List',
		'Modes',
		'Table'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'class initialization' }
TOPlantedDeepTest class >> initialize [

	Chain := 1 -> (2 -> (3 -> (4 -> (5 -> 'end')))).
	Table := Dictionary new.
	1 to: 3000 do: [ :each | Table at: each put: 0 ].
	Drawers := Dictionary new.
	1 to: 3000 do: [ :each | Drawers at: each put: (OrderedCollection with: each) ].
	Modes := Dictionary new.
	1 to: 3000 do: [ :each | Modes at: each put: #fast ].
	List := OrderedCollection withAll: (1 to: 300).
	Letters := String new: 400 withAll: $a
]

{ #category : 'tests' }
TOPlantedDeepTest >> testChainIsAsItWas [

	self assert: Chain value value value value value equals: 'end'
]

{ #category : 'tests' }
TOPlantedDeepTest >> testChangesAMode [

	Modes at: 2500 put: 'fast'.
	self assert: Modes size equals: 3000
]

{ #category : 'tests' }
TOPlantedDeepTest >> testChangesTheChain [

	Chain value value value value value: 'left by a test'.
	self assert: Chain key equals: 1
]

{ #category : 'tests' }
TOPlantedDeepTest >> testChangesTheLetters [

	Letters at: 350 put: $b.
	self assert: Letters size equals: 400
]

{ #category : 'tests' }
TOPlantedDeepTest >> testChangesTheList [

	List at: 250 put: 0.
	self assert: List size equals: 300
]

{ #category : 'tests' }
TOPlantedDeepTest >> testChangesTheTable [

	Table at: 2500 put: 1.
	self assert: Table size equals: 3000
]

{ #category : 'tests' }
TOPlantedDeepTest >> testDrawersAreInTheirPlaces [

	self assert: (Drawers at: 2500) first equals: 2500
]

{ #category : 'tests' }
TOPlantedDeepTest >> testExchangesTwoDrawers [

	| drawer |
	drawer := Drawers at: 2500.
	Drawers at: 2500 put: (Drawers at: 2501).
	Drawers at: 2501 put: drawer.
	self assert: Drawers size equals: 3000
]

{ #category : 'tests' }
TOPlantedDeepTest >> testLettersAreAsTheyWere [

	self deny: (Letters includes: $b)
]

{ #category : 'tests' }
TOPlantedDeepTest >> testListIsAsItWas [

	self assert: (List at: 250) equals: 250
]

{ #category : 'tests' }
TOPlantedDeepTest >> testModesAreSymbols [

	self assert: (Modes at: 2500) identicalTo: #fast
]

{ #category : 'tests' }
TOPlantedDeepTest >> testTableIsAsItWas [

	self assert: (Table at: 2500) equals: 0
]
