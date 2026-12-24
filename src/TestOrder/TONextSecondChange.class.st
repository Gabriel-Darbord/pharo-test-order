"
I make the test wait at a step until the clock has just passed to the next second. The time is the real one, so nothing is there that could not be there without me.

	TONextSecondChange value: '' source: 'time' steps: '3'

With the value `control` the test waits too, but in the middle of a second.
"
Class {
	#name : 'TONextSecondChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TONextSecondChange class >> candidatesFrom: aSight [

	^ (aSight firstPlaces: 'time' limit: 60) collect: [ :each | self value: '' source: 'time' steps: each key ]
]

{ #category : 'choosing' }
TONextSecondChange class >> candidatesFrom: aSight at: anInteger [
	"A test that does not look at the clock itself cannot see that a second ends."

	((aSight stepsOf: 'time') allSatisfy: [ :each | each isOnFile ]) ifTrue: [ ^ #(  ) ].
	^ (aSight firstPlaces: 'time' limit: anInteger) collect: [ :each | self value: '' source: 'time' steps: each key ]
]

{ #category : 'accessing' }
TONextSecondChange class >> kind [

	^ 'second'
]

{ #category : 'choosing' }
TONextSecondChange class >> quickCandidatesFrom: aSight [
	"The start of a new day is the end of a second too, and comes without a wait. But it moves the times of files together with the clock."

	^ aSight stepsOnFiles isEmpty
		  ifTrue: [ #(  ) ]
		  ifFalse: [ self candidatesFrom: aSight at: 4 ]
]

{ #category : 'reducing' }
TONextSecondChange >> control [

	^ self withValue: 'control'
]

{ #category : 'describing' }
TONextSecondChange >> description [

	^ (self isControl
		   ifTrue: [ 'The test waits before its step {1}, but no second ends there.' ]
		   ifFalse: [ 'The test waits before its step {1} until the clock has just passed to the next second.' ]) format: { steps }
]

{ #category : 'describing' }
TONextSecondChange >> howItHappens [

	^ 'Each test that takes some time can meet the end of a second. The shorter the time between the two steps, the rarer it is.'
]

{ #category : 'describing' }
TONextSecondChange >> repair [

	^ 'Read the clock once and use this value everywhere, or accept a small difference. Files and other programs can have a clock that is some milliseconds behind.'
]

{ #category : 'accessing' }
TONextSecondChange >> selector [

	^ #awaitNextSecond:during:
]

{ #category : 'describing' }
TONextSecondChange >> sideEffects [

	^ 'The test takes up to one second longer, and other processes run in this time.'
]

{ #category : 'describing' }
TONextSecondChange >> title [

	^ 'the end of a second between two steps'
]
