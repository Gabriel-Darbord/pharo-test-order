"
I am one thing that a test did while it was watched: a look at the clock, a file that it opened, a send.

	aSight stepsOf: 'time'

My `number` counts the steps of one source. `detail` says what was asked for, such as the path of a file. `places` tells the methods that led to it, the innermost first. They are positions in the code, because to find the text takes too long during a run: see TOReplayer>>textsOfSteps:.
"
Class {
	#name : 'TOStep',
	#superclass : 'Object',
	#instVars : [
		'source',
		'number',
		'detail',
		'places'
	],
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'instance creation' }
TOStep class >> fields: aCollection [

	^ self new setFields: aCollection
]

{ #category : 'accessing' }
TOStep >> detail [

	^ detail
]

{ #category : 'testing' }
TOStep >> isMakingFolder [

	^ (detail substrings: ' ') second = 'createDirectory'
]

{ #category : 'testing' }
TOStep >> isOnFile [

	^ #( 'there' 'absent' ) includes: (detail copyUpTo: Character space)
]

{ #category : 'testing' }
TOStep >> isOnMissingFile [

	^ detail beginsWith: 'absent '
]

{ #category : 'testing' }
TOStep >> isWriting [
	"Answer whether I make a file or a folder."

	^ self isOnFile and: [ #( 'write' 'createDirectory' ) includes: (detail substrings: ' ') second ]
]

{ #category : 'accessing' }
TOStep >> key [
	"Answer what names me in the text of a change."

	^ source = 'send'
		  ifTrue: [ detail ]
		  ifFalse: [ number asString ]
]

{ #category : 'accessing' }
TOStep >> number [

	^ number
]

{ #category : 'accessing' }
TOStep >> path [
	"Answer the path that a step on a file is about. Two words come before it."

	^ (detail copyAfter: Character space) copyAfter: Character space
]

{ #category : 'accessing' }
TOStep >> placeInCode [
	"The last word of the key of a send says which time it runs."

	^ source = 'send'
		  ifTrue: [ (detail splitOn: Character space) allButLast ]
		  ifFalse: [ places ]
]

{ #category : 'accessing' }
TOStep >> places [
	"Answer where the step is, as TOImageScript>>placeOf: writes it, the innermost method first."

	^ places
]

{ #category : 'printing' }
TOStep >> printOn: aStream [

	aStream << source << ' ' << number asString << ': ' << detail
]

{ #category : 'accessing' }
TOStep >> request [
	"Answer the line that asks for my texts: see TOChangeScript>>writeTextsOfSteps:to:."

	^ source = 'send'
		  ifTrue: [
				  {
					  'send'.
					  detail } ]
		  ifFalse: [ { 'places' } , places ]
]

{ #category : 'initialization' }
TOStep >> setFields: fields [

	source := fields first.
	number := fields second asInteger.
	detail := fields third.
	places := fields allButFirst: 3
]

{ #category : 'accessing' }
TOStep >> source [

	^ source
]
