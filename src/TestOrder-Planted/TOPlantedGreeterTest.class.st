"
I am a planted case: a culprit in another package.

- Victim: testGreets
- Culprit: TOPlantedElsewhereTest>>testCompilesGreeting, in the package TestOrder-Planted-Elsewhere, which compiles TOPlantedGreeter>>greeting again with another source
- The other tests change nothing.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedGreeterTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedGreeterTest >> testAddsNumbers [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedGreeterTest >> testGreets [

	self assert: TOPlantedGreeter new greeting equals: 'hello'
]

{ #category : 'tests' }
TOPlantedGreeterTest >> testJoinsStrings [

	self assert: 'ab' , 'c' equals: 'abc'
]
