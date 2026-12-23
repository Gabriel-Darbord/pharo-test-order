"
I am a planted case: a parametrized test with two parameters that print the same text, `a Semaphore()`. The first semaphore has no signal, and the second one has a signal.

- testHasNoSignal passes with the first parameter and fails with the second one.
- So a tool that knows a test only by its name can run the wrong one of the two.

One of my tests fails, and must: I show whether TestOrder runs the right one. Do not repair me.
"
Class {
	#name : 'TOPlantedSemaphoreTest',
	#superclass : 'ParametrizedTestCase',
	#instVars : [
		'semaphore'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'building suites' }
TOPlantedSemaphoreTest class >> testParameters [

	^ ParametrizedTestMatrix new
		  forSelector: #semaphore addOptions: {
				  Semaphore new.
				  (Semaphore new
					   signal;
					   yourself) };
		  yourself
]

{ #category : 'accessing' }
TOPlantedSemaphoreTest >> semaphore: aSemaphore [

	semaphore := aSemaphore
]

{ #category : 'tests' }
TOPlantedSemaphoreTest >> testHasNoSignal [

	self deny: semaphore isSignaled
]
