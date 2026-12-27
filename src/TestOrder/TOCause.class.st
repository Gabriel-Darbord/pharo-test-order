"
I am a change that decides how a test ends, with all that was counted to be sure of it.

	aCauseSearch causes first change description

`change` is as small as the search could make it. `tally` has the runs with it, and `controlTally` those with its control. When the test fails now and then without a change too, `comparison` has as many runs without the change as `tally` has with it. `places` tells the code where it acts, and `snippetTally` how often the code for a stock image did the same.
"
Class {
	#name : 'TOCause',
	#superclass : 'Object',
	#instVars : [
		'change',
		'result',
		'tally',
		'hits',
		'tried',
		'places',
		'snippetTally',
		'control',
		'controlTally',
		'passing',
		'passingTally',
		'comparison'
	],
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'instance creation' }
TOCause class >> change: aChange result: aResult [

	^ self new setChange: aChange result: aResult
]

{ #category : 'accessing' }
TOCause >> change [
	"Answer the smallest change that decides: see TOChange."

	^ change
]

{ #category : 'accessing' }
TOCause >> comparison [
	"Answer the verdicts of the runs with the control, or without a change when there is no control. There are as many as in my tally, to exclude chance. Answer nil when chance was no question: see TOCauseSearch>>isMoreThanChance:."

	^ comparison
]

{ #category : 'accessing' }
TOCause >> comparison: anObject [

	comparison := anObject
]

{ #category : 'accessing' }
TOCause >> control [
	"Answer the change that does the same except for the thing itself, or nil: see TOChange>>control."

	^ control
]

{ #category : 'accessing' }
TOCause >> control: aChange tally: aTally [

	control := aChange.
	controlTally := aTally
]

{ #category : 'accessing' }
TOCause >> controlTally [

	^ controlTally
]

{ #category : 'accessing' }
TOCause >> hits [
	"Answer how many changes of this kind gave this result."

	^ hits
]

{ #category : 'accessing' }
TOCause >> hits: anObject [

	hits := anObject
]

{ #category : 'testing' }
TOCause >> isSameResultAs: aResult [
	"Two passes are the same."

	^ result isFailure
		  ifTrue: [ aResult isSameFailureAs: result ]
		  ifFalse: [ aResult isFailure not ]
]

{ #category : 'accessing' }
TOCause >> passing [
	"Answer a change with which the test passes, for a test that always fails without one. Otherwise answer nil."

	^ passing
]

{ #category : 'accessing' }
TOCause >> passing: aChange tally: aTally [

	passing := aChange.
	passingTally := aTally
]

{ #category : 'accessing' }
TOCause >> passingTally [

	^ passingTally
]

{ #category : 'accessing' }
TOCause >> places [
	"Answer the texts of the steps where the change acts. Each is a list of texts, the innermost method first."

	^ places
]

{ #category : 'accessing' }
TOCause >> places: anObject [

	places := anObject
]

{ #category : 'printing' }
TOCause >> printOn: aStream [

	aStream << change title << ' ('.
	aStream print: change.
	aStream << ')'
]

{ #category : 'accessing' }
TOCause >> result [
	"Answer how the test ends with the change, a TOResult."

	^ result
]

{ #category : 'initialization' }
TOCause >> setChange: aChange result: aResult [

	change := aChange.
	result := aResult.
	places := #(  ).
	hits := 1.
	tried := 1
]

{ #category : 'accessing' }
TOCause >> snippetTally [
	"Answer the verdicts of the runs of the code for a stock image, or nil."

	^ snippetTally
]

{ #category : 'accessing' }
TOCause >> snippetTally: anObject [

	snippetTally := anObject
]

{ #category : 'accessing' }
TOCause >> tally [
	"Answer the verdicts of the runs with the change."

	^ tally
]

{ #category : 'accessing' }
TOCause >> tally: anObject [

	tally := anObject
]

{ #category : 'accessing' }
TOCause >> tried [
	"Answer how many changes of this kind were tried."

	^ tried
]

{ #category : 'accessing' }
TOCause >> tried: anObject [

	tried := anObject
]
