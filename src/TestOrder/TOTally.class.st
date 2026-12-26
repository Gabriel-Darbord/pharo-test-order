"
I am the verdicts of several replays of one order, counted.

	(TOTally of: anOrder verdicts: (oracle verdictsOf: anOrder times: 10)) isAlwaysReproduction
"
Class {
	#name : 'TOTally',
	#superclass : 'Object',
	#instVars : [
		'order',
		'verdicts'
	],
	#category : 'TestOrder-Search',
	#package : 'TestOrder',
	#tag : 'Search'
}

{ #category : 'instance creation' }
TOTally class >> of: anOrder verdicts: aCollection [

	^ self new setOrder: anOrder verdicts: aCollection
]

{ #category : 'copying' }
TOTally >> , aTally [
	"Answer the runs of both, which are of the same order."

	^ self class of: order verdicts: verdicts , aTally verdicts
]

{ #category : 'accessing' }
TOTally >> countOf: aKind [

	^ verdicts count: [ :each | each kind = aKind ]
]

{ #category : 'accessing' }
TOTally >> firstBroken [

	^ verdicts detect: [ :each | each isBroken ]
]

{ #category : 'accessing' }
TOTally >> firstReproduction [
	"Answer the result of the victim, or nil."

	^ (verdicts detect: [ :each | each isReproduction ] ifNone: [ ^ nil ]) result
]

{ #category : 'testing' }
TOTally >> hasBroken [

	^ verdicts anySatisfy: [ :each | each isBroken ]
]

{ #category : 'testing' }
TOTally >> isAlwaysPass [

	^ verdicts allSatisfy: [ :each | each isPass ]
]

{ #category : 'testing' }
TOTally >> isAlwaysReproduction [

	^ verdicts allSatisfy: [ :each | each isReproduction ]
]

{ #category : 'testing' }
TOTally >> isNeverPass [

	^ verdicts noneSatisfy: [ :each | each isPass ]
]

{ #category : 'testing' }
TOTally >> isNeverReproduction [

	^ verdicts noneSatisfy: [ :each | each isReproduction ]
]

{ #category : 'testing' }
TOTally >> isStable [
	"Always the same kind of verdict."

	^ (verdicts collect: [ :each | each kind ] as: Set) size = 1
]

{ #category : 'accessing' }
TOTally >> order [

	^ order
]

{ #category : 'printing' }
TOTally >> printOn: aStream [
	"Such as: failed in the same way 7 of 10 times, passed 3 of 10 times"

	({
		 (#sameFailure -> 'failed in the same way').
		 (#otherFailure -> 'failed in another way').
		 (#passes -> 'passed').
		 (#broke -> 'broke') } select: [ :each | (self countOf: each key) > 0 ])
		do: [ :each | aStream << each value << ' ' << (self countOf: each key) asString << ' of ' << self size asString << ' times' ]
		separatedBy: [ aStream << ', ' ]
]

{ #category : 'initialization' }
TOTally >> setOrder: anOrder verdicts: aCollection [

	order := anOrder.
	verdicts := aCollection asArray
]

{ #category : 'accessing' }
TOTally >> size [

	^ verdicts size
]

{ #category : 'accessing' }
TOTally >> verdicts [

	^ verdicts
]

{ #category : 'converting' }
TOTally >> withVerdictsExpecting: aResult [
	"Answer the same runs, judged again with the failure that must be reproduced."

	^ self class of: order verdicts: (verdicts collect: [ :each | each expecting: aResult ])
]
