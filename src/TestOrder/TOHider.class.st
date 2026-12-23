"
I am one or several tests with which the victim passed when they were added to the final list, at a `place`: before the list, or right before the victim.

	(investigation hiders collect: [ :each | each tests ])

My `tally` counts the verdicts of the replays with my tests. They hide the failure only when the victim passed each time: see `isStable`.
"
Class {
	#name : 'TOHider',
	#superclass : 'Object',
	#instVars : [
		'place',
		'tests',
		'tally'
	],
	#category : 'TestOrder-Search',
	#package : 'TestOrder',
	#tag : 'Search'
}

{ #category : 'instance creation' }
TOHider class >> tests: aCollection at: aPlace tally: aTally [

	^ self new setTests: aCollection at: aPlace tally: aTally
]

{ #category : 'testing' }
TOHider >> isStable [
	"The search saw the victim pass once. This says whether it always does."

	^ tally isAlwaysPass
]

{ #category : 'accessing' }
TOHider >> place [

	^ place
]

{ #category : 'printing' }
TOHider >> printOn: aStream [

	super printOn: aStream.
	aStream << '('.
	tests do: [ :each | aStream print: each ] separatedBy: [ aStream << ' with ' ].
	aStream << ', ' << place << ')'
]

{ #category : 'initialization' }
TOHider >> setTests: aCollection at: aPlace tally: aTally [

	tests := aCollection.
	place := aPlace.
	tally := aTally
]

{ #category : 'accessing' }
TOHider >> tally [

	^ tally
]

{ #category : 'accessing' }
TOHider >> tests [

	^ tests
]
