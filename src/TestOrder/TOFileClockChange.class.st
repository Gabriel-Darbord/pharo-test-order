"
I give a file that the test writes a time that is some milliseconds behind the clock. This matters when a second ends right before: the file then has the second before. My value is the number of the milliseconds.

	TOFileClockChange value: '10' source: 'time' steps: '3'

"
Class {
	#name : 'TOFileClockChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOFileClockChange class >> candidatesFrom: aSight [

	^ self candidatesFrom: aSight limit: 12
]

{ #category : 'choosing' }
TOFileClockChange class >> candidatesFrom: aSight limit: anInteger [
	"A look at the clock comes first, and then the test writes a file. A test that does not ask for the times of a file sees no difference, but the run then costs only a moment."

	| looks writes |
	writes := aSight stepsOnFiles select: [ :each | each isWriting and: [ each isMakingFolder not ] ].
	writes ifEmpty: [ ^ #(  ) ].
	looks := (aSight placesToTry: 'time') select: [ :each | each isOnFile not and: [ each number < writes last number ] ].
	^ (looks first: (anInteger min: looks size)) collect: [ :each | self value: 10 source: 'time' steps: each key ]
]

{ #category : 'accessing' }
TOFileClockChange class >> kind [

	^ 'files'
]

{ #category : 'choosing' }
TOFileClockChange class >> quickCandidatesFrom: aSight [

	^ self candidatesFrom: aSight limit: 3
]

{ #category : 'reducing' }
TOFileClockChange >> control [

	^ self withValue: 'control'
]

{ #category : 'describing' }
TOFileClockChange >> description [

	^ (self isControl
		   ifTrue: [ 'The test waits before its step {1}, but no second ends there, and the times of files are right.' ]
		   ifFalse: [
		   'A second ends right before the step {1}, and a file that is written in the next {2} milliseconds still has the second before.' ])
		  format: {
				  steps.
				  value }
]

{ #category : 'describing' }
TOFileClockChange >> howItHappens [

	^ 'Linux and Windows give a file the time of the last tick of the system, which can be some milliseconds old, and the clock of the image is exact. When a second ends between the two, a new file is one second older than the clock that was read before it.'
]

{ #category : 'describing' }
TOFileClockChange >> repair [

	^ 'Allow a difference of one second when you compare the time of a file with the clock.'
]

{ #category : 'accessing' }
TOFileClockChange >> selector [

	^ #lag:during:
]

{ #category : 'describing' }
TOFileClockChange >> sideEffects [

	^ 'The test takes up to one second longer, and other processes run in this time.'
]

{ #category : 'describing' }
TOFileClockChange >> title [

	^ 'the clock of the files, which is behind when a second ends'
]
