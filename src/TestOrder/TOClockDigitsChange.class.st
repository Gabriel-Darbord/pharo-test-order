"
I make the last digits of the microseconds of the clock zero, as many as my value says.

	TOClockDigitsChange value: 4 source: 'time' steps: 'all'
"
Class {
	#name : 'TOClockDigitsChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOClockDigitsChange class >> candidatesFrom: aSight [

	^ (aSight stepsOf: 'time')
		  detect: [ :each | each isOnFile not ]
		  ifFound: [ :step | #( 1 2 3 4 6 ) collect: [ :each | self value: each source: 'time' steps: 'all' ] ]
		  ifNone: [ #(  ) ]
]

{ #category : 'accessing' }
TOClockDigitsChange class >> kind [

	^ 'digits'
]

{ #category : 'choosing' }
TOClockDigitsChange class >> quickCandidatesFrom: aSight [

	^ (self candidatesFrom: aSight) select: [ :each | #( '4' '6' ) includes: each value ]
]

{ #category : 'reducing' }
TOClockDigitsChange >> actsOn: aStep [

	^ aStep isOnFile not
]

{ #category : 'testing' }
TOClockDigitsChange >> canExplain: aResult [
	"Code can wait until the clock gives a value with other digits. With me it waits until the time limit of SUnit, and a real clock gives such a value after a moment."

	^ aResult exceptionName ~= 'TestTookTooMuchTime'
]

{ #category : 'reducing' }
TOClockDigitsChange >> control [
	"No clock counts whole seconds only. So a test that fails because two looks give the same second depends on my work, and not on the zeros. A clock with shorter steps exists, and then two equal looks are an answer too."

	^ value = '6' ifTrue: [ self withValue: '6 142857' ]
]

{ #category : 'describing' }
TOClockDigitsChange >> description [

	value substrings size = 1 ifFalse: [
		^ 'The clock goes on in steps of a second, and its microseconds end with {1}.' format: { value substrings second } ].
	^ 'The microseconds of the clock end with {1} zeros{2}.' format: {
			  value.
			  (steps = 'all'
				   ifTrue: [ '' ]
				   ifFalse: [ ' at the step ' , steps ]) }
]

{ #category : 'describing' }
TOClockDigitsChange >> howItHappens [

	^ 'The clock counts microseconds, and some of its values end with zeros. On some systems its steps are so long that all of them do, and that two looks give the same time.'
]

{ #category : 'reducing' }
TOClockDigitsChange >> mixesWhenReduced [
	"With zeros at the second look only, a wait of 50 milliseconds seems to take a negative time, or nearly a second."

	^ true
]

{ #category : 'describing' }
TOClockDigitsChange >> repair [

	^ 'Do not depend on how many digits are printed, and do not expect that two looks at the clock differ. Or give the code a time that the test chooses.'
]

{ #category : 'accessing' }
TOClockDigitsChange >> selector [

	^ #coarsen:during:
]

{ #category : 'describing' }
TOClockDigitsChange >> sideEffects [

	^ 'Two looks at the clock can give the same time.'
]

{ #category : 'describing' }
TOClockDigitsChange >> title [

	^ 'the last digits of the clock'
]
