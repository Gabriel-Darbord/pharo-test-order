"
I am a planted case: a parametrized test, of which one parameter is the culprit. Each of my tests runs with the numbers 1, 2 and 3.

- Victim: testNeedsNoTwo, with the number 1
- Culprit: testLeavesNumber with the number 2, which is the only one that the victim does not accept in the class variable Seen
- testNumberIsSmall changes nothing.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedParametrizedTest',
	#superclass : 'ParametrizedTestCase',
	#instVars : [
		'number'
	],
	#classVars : [
		'Seen'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'building suites' }
TOPlantedParametrizedTest class >> testParameters [

	^ ParametrizedTestMatrix new
		  forSelector: #number addOptions: #( 1 2 3 );
		  yourself
]

{ #category : 'accessing' }
TOPlantedParametrizedTest >> number [

	^ number
]

{ #category : 'accessing' }
TOPlantedParametrizedTest >> number: anInteger [

	number := anInteger
]

{ #category : 'tests' }
TOPlantedParametrizedTest >> testLeavesNumber [

	Seen := (Seen ifNil: [ #(  ) ]) copyWith: self number.
	self assert: Seen last equals: self number
]

{ #category : 'tests' }
TOPlantedParametrizedTest >> testNeedsNoTwo [

	self deny: (Seen isNotNil and: [ Seen includes: 2 ])
]

{ #category : 'tests' }
TOPlantedParametrizedTest >> testNumberIsSmall [

	self assert: self number < 4
]
