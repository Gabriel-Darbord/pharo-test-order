"
I am a planted case: a parametrized test whose parameters are in a registry, which the class variable Registry keeps. Each parameter holds the registry too. The two parameters print the same text, `a TOPlantedItem`, and have the numbers 1 and 2.

- Each time that my suite is built, it has new parameters. The registry holds the ones of all the suites.
- testHasNumberOne passes with the first parameter and fails with the second one.
- So a tool that takes each object of the registry only for itself does not find my tests again, and a tool that knows a test only by its name can run the wrong one of the two.

One of my tests fails, and must: I show whether TestOrder runs the right one. Do not repair me.

"
Class {
	#name : 'TOPlantedRegisteredTest',
	#superclass : 'ParametrizedTestCase',
	#instVars : [
		'item'
	],
	#classVars : [
		'Registry'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'building suites' }
TOPlantedRegisteredTest class >> testParameters [

	Registry ifNil: [ Registry := OrderedCollection new ].
	^ ParametrizedTestMatrix new
		  forSelector: #item addOptions: ((1 to: 2) collect: [ :each | Registry add: (TOPlantedItem in: Registry number: each) ]);
		  yourself
]

{ #category : 'accessing' }
TOPlantedRegisteredTest >> item: anItem [

	item := anItem
]

{ #category : 'tests' }
TOPlantedRegisteredTest >> testHasNumberOne [

	self assert: (item registry includes: item).
	self assert: item number equals: 1
]
