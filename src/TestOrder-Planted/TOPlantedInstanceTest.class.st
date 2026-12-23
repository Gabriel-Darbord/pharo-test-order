"
I am a planted case: a test that fails when the same instance of it runs twice, one time after the other.

- testIsAnotherInstance keeps its receiver in the class variable Last, and checks that it is not the one of the last time.
- Two instances of it both pass. One instance that runs twice fails the second time, and its first run is the culprit.
- So a tool that makes one instance out of two finds a failure that was not there.

My test fails in some suites, and must: I show what TestOrder finds. Do not repair me.

"
Class {
	#name : 'TOPlantedInstanceTest',
	#superclass : 'TestCase',
	#classVars : [
		'Last'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedInstanceTest >> testIsAnotherInstance [

	| isAnother |
	isAnother := Last ~~ self.
	Last := self.
	self assert: isAnother
]
