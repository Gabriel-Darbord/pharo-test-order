"
I set the clock to another date and time when the test starts. The clock goes on from there.

	TODateChange value: '2028 2 29 14 25 36' source: 'time' steps: 'all'

`moments` on my class side answers the ones to try. My control is an ordinary moment one week from now.
"
Class {
	#name : 'TODateChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TODateChange class >> candidatesFrom: aSight [

	^ (aSight stepsOf: 'time')
		  detect: [ :each | each isOnFile not ]
		  ifFound: [ :step | self moments collect: [ :each | self value: each source: 'time' steps: 'all' ] ]
		  ifNone: [ #(  ) ]
]

{ #category : 'accessing' }
TODateChange class >> kind [

	^ 'date'
]

{ #category : 'choosing' }
TODateChange class >> moments [
	"Days that are special, then times of the day that are, then the other days of a week. The hours, minutes and seconds of the first ones have two digits and are no limit of anything."

	| today leapYear ordinary year |
	today := Date today.
	year := today year + 1.
	leapYear := year.
	[ Year isLeapYear: leapYear ] whileFalse: [ leapYear := leapYear + 1 ].
	ordinary := self ordinaryDayAfter: today.
	^ {
		  (leapYear asString , ' 2 29 14 25 36').
		  (year asString , ' 1 1 14 25 36').
		  (today year asString , ' 12 31 14 25 36').
		  (year asString , ' 3 31 14 25 36').
		  (year asString , ' 9 5 14 25 36').
		  ((year + 10) asString , ' 6 15 14 25 36').
		  (self textOf: ordinary time: '0 0 20').
		  (self textOf: ordinary time: '9 5 7').
		  (self textOf: ordinary time: '12 0 20').
		  (self textOf: ordinary time: '23 58 40') }
	  , ((1 to: 6) collect: [ :each | self textOf: (ordinary addDays: each) time: '14 25 36' ])
]

{ #category : 'choosing' }
TODateChange class >> ordinaryDayAfter: aDate [
	"A Wednesday in the middle of a month, at least one week later. No end of a month, of a year or of a week is near."

	| day |
	day := aDate addDays: 7.
	[ day dayOfWeekName = #Wednesday and: [ day dayOfMonth between: 12 and: 18 ] ] whileFalse: [ day := day addDays: 1 ].
	^ day
]

{ #category : 'choosing' }
TODateChange class >> ordinaryMoment [

	^ self textOf: (self ordinaryDayAfter: Date today) time: '14 25 36'
]

{ #category : 'choosing' }
TODateChange class >> quickCandidatesFrom: aSight [
	"A leap day, the first and the last day of a year, right after midnight, and a time whose numbers have one digit."

	^ (self candidatesFrom: aSight) in: [ :all | all isEmpty ifTrue: [ #(  ) ] ifFalse: [ all atAll: #( 1 2 3 7 8 ) ] ]
]

{ #category : 'choosing' }
TODateChange class >> textOf: aDate time: aString [

	^ ' ' join: {
			  aDate year asString.
			  aDate monthIndex asString.
			  aDate dayOfMonth asString.
			  aString }
]

{ #category : 'reducing' }
TODateChange >> control [
	"An ordinary moment, one week from now. When this fails too, the test compares the clock with something that does not move with it."

	^ self withValue: self class ordinaryMoment
]

{ #category : 'describing' }
TODateChange >> description [

	^ 'The clock says {1} when the test starts.' format: { self moment }
]

{ #category : 'describing' }
TODateChange >> howItHappens [

	^ 'The test runs on another day, or at another time of the day.'
]

{ #category : 'reducing' }
TODateChange >> keysIn: aSight [

	^ #(  )
]

{ #category : 'accessing' }
TODateChange >> moment [
	"Such as 2028-02-29 14:25:36"

	| numbers |
	numbers := value substrings collect: [ :each | each padLeftTo: 2 with: $0 ].
	^ '{1}-{2}-{3} {4}:{5}:{6}' format: numbers
]

{ #category : 'describing' }
TODateChange >> repair [

	^ 'Give the code a date that the test chooses, and do not take the one of today.'
]

{ #category : 'accessing' }
TODateChange >> selector [

	^ #shift:during:
]

{ #category : 'describing' }
TODateChange >> sideEffects [

	^ 'The clock and the times of files move together. What other programs write has the real time.'
]

{ #category : 'describing' }
TODateChange >> title [

	^ 'the date or the time of the day'
]
