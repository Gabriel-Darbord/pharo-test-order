"
I am one suite among many that run one after the other in one copy of the image, under changes of my own. TOShake makes me, because a fresh copy for each test of a package and for each change would take too long.

	job := TOJob tests: { aTest } changes: { aChange }.
	job readFrom: aLog at: 1.
	job hasFailed

A test can be in many jobs of one run, so my suite holds copies of the tests.
"
Class {
	#name : 'TOJob',
	#superclass : 'Object',
	#instVars : [
		'tests',
		'changes',
		'suite',
		'results',
		'sight',
		'isBroken'
	],
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'instance creation' }
TOJob class >> tests: someTests changes: someChanges [

	^ self new setTests: someTests changes: someChanges
]

{ #category : 'accessing' }
TOJob >> beBroken [

	isBroken := true
]

{ #category : 'accessing' }
TOJob >> changes [

	^ changes
]

{ #category : 'accessing' }
TOJob >> failedTests [

	^ tests select: [ :each | (self resultOf: each) isNotNil and: [ (self resultOf: each) isFailure ] ]
]

{ #category : 'accessing' }
TOJob >> hasFailed [

	^ self failedTests isNotEmpty
]

{ #category : 'accessing' }
TOJob >> hasPassed [
	"A test that was skipped did not pass."

	^ results isNotEmpty and: [
		  results allSatisfy: [ :each | each isNotNil and: [ #( 'passed' 'expected failure' ) includes: each outcome ] ] ]
]

{ #category : 'accessing' }
TOJob >> isBroken [
	"Answer whether the run stopped while I was running."

	^ isBroken
]

{ #category : 'accessing' }
TOJob >> readFrom: aLog at: anIndex [
	"The index is the place of my suite in the run. A test without a result that the image knows was running when the run stopped."

	sight := aLog sights at: anIndex.
	results := suite tests collect: [ :each | aLog resultOf: each ].
	isBroken := (1 to: results size) anySatisfy: [ :each |
		            (results at: each) isNil and: [ (aLog isMissing: (suite tests at: each)) not ] ]
]

{ #category : 'accessing' }
TOJob >> resultOf: aTest [
	"Answer nil for a test that did not run."

	^ results at: (tests identityIndexOf: aTest) ifAbsent: [ nil ]
]

{ #category : 'accessing' }
TOJob >> setTests: someTests changes: someChanges [

	tests := someTests asArray.
	changes := someChanges.
	suite := TOSuite named: tests first className tests: (tests collect: [ :each | each copy ]).
	isBroken := false.
	results := #(  )
]

{ #category : 'accessing' }
TOJob >> sight [
	"Answer what the tests asked for, when my changes only watch: see TOWatch."

	^ sight
]

{ #category : 'accessing' }
TOJob >> suite [

	^ suite
]

{ #category : 'accessing' }
TOJob >> tests [

	^ tests
]
