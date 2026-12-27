"
I put the computer into another time zone. The value is its distance from UTC in minutes, or `control` for the zone that is there.

	TOTimeZoneChange value: -720 source: 'time' steps: 'all'
"
Class {
	#name : 'TOTimeZoneChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOTimeZoneChange class >> candidatesFrom: aSight [
	"UTC, and zones that are far away or not at a full hour."

	^ (aSight sees: 'zone')
		  ifTrue: [ #( 0 840 -720 330 -210 ) collect: [ :each | self value: each source: 'time' steps: 'all' ] ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'accessing' }
TOTimeZoneChange class >> kind [

	^ 'zone'
]

{ #category : 'choosing' }
TOTimeZoneChange class >> quickCandidatesFrom: aSight [
	"The two ends of the world."

	^ (self candidatesFrom: aSight) select: [ :each | #( '840' '-720' ) includes: each value ]
]

{ #category : 'accessing' }
TOTimeZoneChange >> chosenStepsIn: aSight [

	^ aSight stepsOf: 'zone'
]

{ #category : 'reducing' }
TOTimeZoneChange >> control [

	^ self withValue: 'control'
]

{ #category : 'describing' }
TOTimeZoneChange >> description [

	| minutes |
	self isControl ifTrue: [ ^ 'The local time zone is the usual one, but has another name.' ].
	minutes := value asInteger.
	^ 'The local time is UTC{1}{2}:{3}.' format: {
			  (minutes < 0
				   ifTrue: [ '-' ]
				   ifFalse: [ '+' ]).
			  (minutes abs // 60 printPaddedWith: $0 to: 2).
			  (minutes abs \\ 60 printPaddedWith: $0 to: 2) }
]

{ #category : 'describing' }
TOTimeZoneChange >> howItHappens [

	^ 'The computer is in another country, or uses UTC as servers do.'
]

{ #category : 'reducing' }
TOTimeZoneChange >> keysIn: aSight [

	^ #(  )
]

{ #category : 'describing' }
TOTimeZoneChange >> repair [

	^ 'Compare times with an offset that the test gives, or compare in UTC.'
]

{ #category : 'accessing' }
TOTimeZoneChange >> selector [

	^ #moveZone:during:
]

{ #category : 'describing' }
TOTimeZoneChange >> sideEffects [

	^ 'The times of files move with the zone. What other programs write does not.'
]

{ #category : 'describing' }
TOTimeZoneChange >> title [

	^ 'the time zone'
]
