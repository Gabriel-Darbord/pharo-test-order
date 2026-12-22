"
I am the other half of the planted case TOPlantedGreeterTest: my test testCompilesGreeting is its culprit.
"
Class {
	#name : 'TOPlantedElsewhereTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Planted-Elsewhere',
	#package : 'TestOrder-Planted-Elsewhere'
}

{ #category : 'tests' }
TOPlantedElsewhereTest >> testCompilesGreeting [

	TOPlantedGreeter
		compile: 'greeting

	^ ''bye'''
		classified: 'greeting'.
	self assert: TOPlantedGreeter new greeting equals: 'bye'
]

{ #category : 'tests' }
TOPlantedElsewhereTest >> testJoinsStrings [

	self assert: 'ab' , 'c' equals: 'abc'
]

{ #category : 'tests' }
TOPlantedElsewhereTest >> testReversesArrays [

	self assert: #( 1 2 ) reversed equals: #( 2 1 )
]
