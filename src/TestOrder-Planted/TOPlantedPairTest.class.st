"
I am a planted case: a parametrized test with two parameters that hold alike objects. The first pair holds one object twice, and the second pair holds two objects.

- testHoldsOneObject passes with the first parameter and fails with the second one.
- Both cases have the same name, and each object of one pair is like each object of the other one. So a tool that does not look at which object is which can run the wrong one of the two.

One of my tests fails, and must: I show whether TestOrder runs the right one. Do not repair me.

"
Class {
	#name : 'TOPlantedPairTest',
	#superclass : 'ParametrizedTestCase',
	#instVars : [
		'pair'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'building suites' }
TOPlantedPairTest class >> testParameters [

	| shared |
	shared := Object new.
	^ ParametrizedTestMatrix new
		  forSelector: #pair addOptions: {
				  {
					  shared.
					  shared }.
				  {
					  Object new.
					  Object new } };
		  yourself
]

{ #category : 'accessing' }
TOPlantedPairTest >> pair: anArray [

	pair := anArray
]

{ #category : 'tests' }
TOPlantedPairTest >> testHoldsOneObject [

	self assert: pair first identicalTo: pair second
]
