"
I let a new day begin right before a step. All the steps before it see the end of the day before.

	TOMidnightChange value: '2027 1 1' source: 'time' steps: '2'
"
Class {
	#name : 'TOMidnightChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOMidnightChange class >> candidatesFrom: aSight [
	"The first step comes before midnight, so there must be a second one. The next year begins on the day that I take, and so does a month."

	| looks |
	looks := (aSight firstPlaces: 'time' limit: 20) reject: [ :each | each isOnFile or: [ each number = 1 ] ].
	^ looks collect: [ :each | self value: (Date today year + 1) asString , ' 1 1' source: 'time' steps: each key ]
]

{ #category : 'accessing' }
TOMidnightChange class >> kind [

	^ 'midnight'
]

{ #category : 'choosing' }
TOMidnightChange class >> quickCandidatesFrom: aSight [

	| all |
	all := self candidatesFrom: aSight.
	^ all first: (3 min: all size)
]

{ #category : 'choosing' }
TOMidnightChange >> changesToConfirmIn: aSight [
	"The start of a day is the end of a second too, which comes much more often."

	^ {
		  (TONextSecondChange value: '' source: source steps: steps).
		  self }
]

{ #category : 'reducing' }
TOMidnightChange >> control [
	"The same step to the next second, but in the middle of a day. When this fails too, the test measures how long something takes, and the second that I add is too much for it."

	^ self withValue: TODateChange ordinaryMoment
]

{ #category : 'describing' }
TOMidnightChange >> description [

	^ (value substrings size = 3
		   ifTrue: [ 'The day {1} begins right before the step {2}.' ]
		   ifFalse: [ 'A second ends right before the step {2}, in the middle of the day {1}.' ]) format: {
			  ('-' join: ((value substrings first: 3) collect: [ :each | each padLeftTo: 2 with: $0 ])).
			  steps }
]

{ #category : 'describing' }
TOMidnightChange >> howItHappens [

	^ 'A test that runs at midnight can meet it.'
]

{ #category : 'describing' }
TOMidnightChange >> repair [

	^ 'Read the date and the time once, with `DateAndTime now`, and take both from this value.'
]

{ #category : 'accessing' }
TOMidnightChange >> selector [

	^ #cross:during:
]

{ #category : 'describing' }
TOMidnightChange >> sideEffects [

	^ 'The clock and the times of files move together. What other programs write has the real time.'
]

{ #category : 'describing' }
TOMidnightChange >> title [

	^ 'the start of a new day between two steps'
]
