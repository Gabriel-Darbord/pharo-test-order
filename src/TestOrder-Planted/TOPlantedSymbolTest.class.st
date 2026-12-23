"
I am a planted case: a culprit that leaves a string in the place of a symbol with the same letters.

- Victim: testModeIsASymbol
- Culprit: testLeavesAString, which sets the class variable Mode
- The right answer names Mode, and shows that the symbol became a string.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.

"
Class {
	#name : 'TOPlantedSymbolTest',
	#superclass : 'TestCase',
	#classVars : [
		'Mode'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'class initialization' }
TOPlantedSymbolTest class >> initialize [

	Mode := #fast
]

{ #category : 'tests' }
TOPlantedSymbolTest >> testLeavesAString [

	Mode := 'fast'.
	self assert: Mode size equals: 4
]

{ #category : 'tests' }
TOPlantedSymbolTest >> testModeIsASymbol [

	self assert: Mode identicalTo: #fast
]
