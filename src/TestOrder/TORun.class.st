"
I am a run of tests that took place: the order of the tests, the result of each when it is known, and the image and the VM.

I am written to a file and read back:

	run writeTo: 'failing.run' asFileReference.
	TORun readFrom: 'failing.run' asFileReference

The file is text, one line for each suite, resource and test, with fields separated by tabs. TORunFormat describes it. I replace a file only when it holds a run.

TORecorder makes me, from tests that it runs or from what a run on a CI server left. `deprecationsAsErrors` tells that the run treated deprecated messages as errors, as the CI of Pharo does. A replay must do the same, because it decides which tests fail. My `origin` says where I come from, for a reader.

`interruption` says why the run stopped before its end, such as a time limit, and is empty when it came to its end. I hold only the tests that began, so the last one is then the test that was running, and it has no result.
"
Class {
	#name : 'TORun',
	#superclass : 'Object',
	#instVars : [
		'order',
		'results',
		'imageVersion',
		'vmVersion',
		'deprecationsAsErrors',
		'origin',
		'interruption'
	],
	#category : 'TestOrder-Orders',
	#package : 'TestOrder',
	#tag : 'Orders'
}

{ #category : 'instance creation' }
TORun class >> order: anOrder [

	^ self new
		  order: anOrder;
		  yourself
]

{ #category : 'files' }
TORun class >> outputAt: aFileReference [
	"Answer the file for a run. It replaces only the file of another run."

	^ TOOutputFile at: aFileReference line: 1 is: TORunFormat firstLine
]

{ #category : 'instance creation' }
TORun class >> readFrom: aFileReference [

	aFileReference exists ifFalse: [ TOError signal: 'There is no file ' , aFileReference fullName ].
	^ aFileReference readStreamDo: [ :stream | (TORunFormat on: stream) read ]
]

{ #category : 'accessing' }
TORun >> deprecationsAsErrors [

	^ deprecationsAsErrors
]

{ #category : 'accessing' }
TORun >> deprecationsAsErrors: aBoolean [

	deprecationsAsErrors := aBoolean
]

{ #category : 'results' }
TORun >> failures [
	"Answer the tests that failed, in their order."

	^ order tests select: [ :each | (self resultOf: each) isNotNil and: [ (self resultOf: each) isFailure ] ]
]

{ #category : 'accessing' }
TORun >> imageVersion [

	^ imageVersion
]

{ #category : 'accessing' }
TORun >> imageVersion: aString [

	imageVersion := aString
]

{ #category : 'initialization' }
TORun >> initialize [

	super initialize.
	results := IdentityDictionary new.
	imageVersion := ''.
	vmVersion := ''.
	origin := ''.
	interruption := ''.
	deprecationsAsErrors := false
]

{ #category : 'accessing' }
TORun >> interruption [

	^ interruption
]

{ #category : 'accessing' }
TORun >> interruption: aString [

	interruption := aString
]

{ #category : 'testing' }
TORun >> isInterrupted [

	^ interruption isNotEmpty
]

{ #category : 'accessing' }
TORun >> order [

	^ order
]

{ #category : 'accessing' }
TORun >> order: anOrder [

	order := anOrder
]

{ #category : 'results' }
TORun >> orderUntil: aTest [

	^ order upTo: aTest
]

{ #category : 'accessing' }
TORun >> origin [

	^ origin
]

{ #category : 'accessing' }
TORun >> origin: aString [

	origin := aString
]

{ #category : 'printing' }
TORun >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << order size asString << ' tests, ' << self failures size asString << ' failures)'
]

{ #category : 'results' }
TORun >> resultOf: aTest [
	"Answer nil when nobody told the result."

	^ results at: aTest ifAbsent: [ nil ]
]

{ #category : 'results' }
TORun >> resultOf: aTest put: aResult [

	results at: aTest put: aResult
]

{ #category : 'results' }
TORun >> testNamed: aString [
	"A name can mean several tests, when a class runs twice or when the parameters are left out. The one that failed is meant then."

	| found |
	found := order tests select: [ :each | each isNamed: aString ].
	found ifEmpty: [ TOError signal: 'The run has no test named ' , aString ].
	^ found detect: [ :each | (self resultOf: each) isNotNil and: [ (self resultOf: each) isFailure ] ] ifNone: [ found last ]
]

{ #category : 'accessing' }
TORun >> vmVersion [

	^ vmVersion
]

{ #category : 'accessing' }
TORun >> vmVersion: aString [

	vmVersion := aString
]

{ #category : 'files' }
TORun >> writeTo: aFileReference [

	(self class outputAt: aFileReference) write: [ :stream | (TORunFormat on: stream) write: self ]
]
