"
I am a planted case: a victim that fails without any other test.

- Victim: testAlwaysFails
- Culprit: none. The right answer is that the victim fails alone.

My victim must fail: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedAloneTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedAloneTest >> testAddsNumbers [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedAloneTest >> testAlwaysFails [

	self assert: 3 + 4 equals: 8
]

{ #category : 'tests' }
TOPlantedAloneTest >> testFailsInABlock [

	#( 3 4 ) do: [ :each | #( 4 5 ) do: [ :other | self assert: each < other ] ]
]

{ #category : 'tests' }
TOPlantedAloneTest >> testJoinsStrings [

	self assert: 'ab' , 'c' equals: 'abc'
]
