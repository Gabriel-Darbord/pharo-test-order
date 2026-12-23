"
I say what a replay tells about its victim, the last test of the order. There are four of me: the victim `passes`, it `fails in the same way` as in the run to explain, it `fails in another way`, or the run `broke` before the victim ended. Only the second counts as a reproduction.

	(TOVerdict of: aLog expecting: aResult) isReproduction

Without a result to expect, any failure of the victim is the one that is searched.

My `reason` says why the run broke.
"
Class {
	#name : 'TOVerdict',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'result',
		'reason'
	],
	#category : 'TestOrder-Replay',
	#package : 'TestOrder',
	#tag : 'Replay'
}

{ #category : 'instance creation' }
TOVerdict class >> broke: aString [

	^ self kind: #broke result: nil reason: aString
]

{ #category : 'instance creation' }
TOVerdict class >> failsInAnotherWayWith: aResult [

	^ self kind: #otherFailure result: aResult reason: ''
]

{ #category : 'instance creation' }
TOVerdict class >> failsWith: aResult [

	^ self kind: #sameFailure result: aResult reason: ''
]

{ #category : 'instance creation' }
TOVerdict class >> kind: aSymbol result: aResult reason: aString [

	^ self new setKind: aSymbol result: aResult reason: aString
]

{ #category : 'instance creation' }
TOVerdict class >> of: aResult expecting: expectedResult [
	"A victim that is skipped did not fail."

	aResult isFailure ifFalse: [ ^ self kind: #passes result: aResult reason: '' ].
	^ (expectedResult isNil or: [ aResult isSameFailureAs: expectedResult ])
		  ifTrue: [ self failsWith: aResult ]
		  ifFalse: [ self failsInAnotherWayWith: aResult ]
]

{ #category : 'instance creation' }
TOVerdict class >> passes [

	^ self kind: #passes result: (TOResult outcome: 'passed') reason: ''
]

{ #category : 'printing' }
TOVerdict class >> textFor: aSymbol [

	^ Dictionary new
		  at: #passes put: 'passes';
		  at: #sameFailure put: 'fails in the same way';
		  at: #otherFailure put: 'fails in another way';
		  at: #broke put: 'broke';
		  at: aSymbol
]

{ #category : 'converting' }
TOVerdict >> expecting: aResult [

	^ self isBroken
		  ifTrue: [ self ]
		  ifFalse: [ self class of: result expecting: aResult ]
]

{ #category : 'testing' }
TOVerdict >> isBroken [

	^ kind = #broke
]

{ #category : 'testing' }
TOVerdict >> isOtherFailure [

	^ kind = #otherFailure
]

{ #category : 'testing' }
TOVerdict >> isPass [

	^ kind = #passes
]

{ #category : 'testing' }
TOVerdict >> isReproduction [

	^ kind = #sameFailure
]

{ #category : 'accessing' }
TOVerdict >> kind [

	^ kind
]

{ #category : 'printing' }
TOVerdict >> printOn: aStream [

	aStream << (self class textFor: kind).
	self isBroken ifTrue: [ aStream << ': ' << reason ].
	self isOtherFailure ifFalse: [ ^ self ].
	aStream << ': '.
	aStream print: result
]

{ #category : 'accessing' }
TOVerdict >> reason [

	^ reason
]

{ #category : 'accessing' }
TOVerdict >> result [

	^ result
]

{ #category : 'initialization' }
TOVerdict >> setKind: aSymbol result: aResult reason: aString [

	kind := aSymbol.
	result := aResult.
	reason := aString
]
