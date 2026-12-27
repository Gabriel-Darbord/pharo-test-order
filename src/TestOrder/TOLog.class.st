"
I read what TOImageScript wrote while it ran a plan, also when the run stopped before its end: then I know which test was running.

	(TOLog order: anOrder readFrom: 'log.txt' asFileReference) resultOf: anOrder victim

A run that stopped has no texts of the statements that failed. `failuresWithoutText` answers what to ask a fresh image, and `readTexts:` reads its answer.
"
Class {
	#name : 'TOLog',
	#superclass : 'Object',
	#instVars : [
		'order',
		'results',
		'missing',
		'runningNumber',
		'imageVersion',
		'vmVersion',
		'resources',
		'brokenText',
		'isDone',
		'isTimedOut',
		'state',
		'exitCode',
		'output',
		'begun',
		'places',
		'sights'
	],
	#category : 'TestOrder-Replay',
	#package : 'TestOrder',
	#tag : 'Replay'
}

{ #category : 'instance creation' }
TOLog class >> order: anOrder readFrom: aFileReference [

	^ self new
		  order: anOrder;
		  read: aFileReference;
		  yourself
]

{ #category : 'converting' }
TOLog >> asRun [
	"Answer the run that I tell about, with the resources that its suites used. A test that did not begin is not a part of the run."

	| run whole tests |
	whole := TOOrder suites: (order suites withIndexCollect: [ :each :index |
				          (TOSuite named: each name tests: each tests resources: (resources at: index ifAbsent: [ #(  ) ]))
					          seed: each seed;
					          yourself ]).
	run := TORun order: (whole keeping: self begunTests).
	run imageVersion: imageVersion.
	run vmVersion: vmVersion.
	isDone ifFalse: [ run interruption: self reasonOfBreak ].
	tests := order tests.
	results keysAndValuesDo: [ :number :result | run resultOf: (tests at: number) put: result ].
	^ run
]

{ #category : 'accessing' }
TOLog >> begunTests [

	^ begun asArray sort collect: [ :each | order tests at: each ]
]

{ #category : 'accessing' }
TOLog >> brokenText [

	^ brokenText
]

{ #category : 'accessing' }
TOLog >> failuresWithoutText [
	"A run that is stopped tells where a test failed, but not the text of the statement. Answer a request for these texts: see TOImageScript>>writeTextsOfFailures:to:."

	^ places keys sorted
		  select: [ :each | (places at: each) size > 2 and: [ (results includesKey: each) and: [ (results at: each) hasDetails not ] ] ]
		  thenCollect: [ :each |
				  {
					  'failure'.
					  each } , ((places at: each) allButFirst: 2) ]
]

{ #category : 'accessing' }
TOLog >> imageVersion [

	^ imageVersion
]

{ #category : 'initialization' }
TOLog >> initialize [

	super initialize.
	results := Dictionary new.
	places := Dictionary new.
	missing := Set new.
	begun := Set new.
	resources := OrderedCollection new.
	sights := OrderedCollection new.
	imageVersion := ''.
	vmVersion := ''.
	isDone := false.
	isTimedOut := false
]

{ #category : 'accessing' }
TOLog >> isDone [

	^ isDone
]

{ #category : 'accessing' }
TOLog >> isMissing: aTest [

	^ missing includes: (order tests identityIndexOf: aTest)
]

{ #category : 'accessing' }
TOLog >> missingTests [

	^ missing asArray sort collect: [ :each | order tests at: each ]
]

{ #category : 'reading' }
TOLog >> noteEndOf: aCopy [
	"Keep what is needed of a copy, which is deleted next."

	isTimedOut := aCopy isTimedOut.
	exitCode := aCopy exitCode.
	output := aCopy output.
	state := aCopy contentsOf: 'state.txt'
]

{ #category : 'reading' }
TOLog >> order: anOrder [

	order := anOrder
]

{ #category : 'accessing' }
TOLog >> output [

	^ output
]

{ #category : 'private' }
TOLog >> putFailure: aNumber exceptionName: anExceptionName assertion: anAssertion messageText: aText [

	| result |
	result := results at: aNumber.
	results at: aNumber put: ((TOResult
			  outcome: result outcome
			  exceptionName: anExceptionName
			  assertion: anAssertion
			  messageText: aText)
			 milliseconds: result milliseconds;
			 yourself)
]

{ #category : 'reading' }
TOLog >> read: aFileReference [
	"A line that has no end was cut when the run was stopped, so its fields can be missing."

	aFileReference exists ifFalse: [ ^ self ].
	(TOImageScript new linesIn: aFileReference) do: [ :each | self readLine: each ]
]

{ #category : 'reading' }
TOLog >> readEnd: fields [
	"The line about the failure came before this one. The statement that failed comes at the end of the log."

	| number failure |
	number := fields second asInteger.
	failure := places at: number ifAbsent: [ #( '' '' ) ].
	runningNumber := nil.
	results at: number put: ((TOResult
			  outcome: fields third
			  exceptionName: failure first
			  assertion: ''
			  messageText: failure second)
			 milliseconds: fields fourth asInteger;
			 yourself)
]

{ #category : 'reading' }
TOLog >> readFailure: fields [

	self
		putFailure: fields second asInteger
		exceptionName: fields third
		assertion: fields fourth
		messageText: fields fifth
]

{ #category : 'reading' }
TOLog >> readLine: fields [

	| word |
	word := fields first.
	word = 'done' ifTrue: [ isDone := true ].
	fields size < 2 ifTrue: [ ^ self ].
	word = 'image' ifTrue: [ imageVersion := fields second ].
	word = 'vm' ifTrue: [ vmVersion := fields second ].
	word = 'suite' ifTrue: [
			resources add: (fields allButFirst: 2).
			sights add: TOSight new ].
	word = 'begin' ifTrue: [
			runningNumber := fields second asInteger.
			begun add: runningNumber ].
	word = 'missing' ifTrue: [ missing add: fields second asInteger ].
	word = 'broken' ifTrue: [ brokenText := fields second ].
	word = 'failed' ifTrue: [ places at: fields second asInteger put: (fields allButFirst: 2) ].
	word = 'seen' ifTrue: [ sights last add: (TOStep fields: fields allButFirst) ].
	word = 'count' ifTrue: [ sights last countOf: fields second put: fields third asInteger ].
	(word = 'end' and: [ fields size = 4 ]) ifTrue: [ self readEnd: fields ].
	(word = 'failure' and: [ fields size = 5 ]) ifTrue: [ self readFailure: fields ]
]

{ #category : 'reading' }
TOLog >> readTexts: lines [
	"Read the answers to the request that failuresWithoutText makes."

	lines select: [ :each | each first = 'failure' ] thenDo: [ :each |
			| number |
			number := each second asInteger.
			self
				putFailure: number
				exceptionName: (places at: number) first
				assertion: each third
				messageText: (places at: number) second ]
]

{ #category : 'private' }
TOLog >> reasonOfBreak [

	^ String streamContents: [ :stream |
			  isTimedOut
				  ifTrue: [ stream << 'the time limit was reached' ]
				  ifFalse: [
						  brokenText
							  ifNil: [ stream << 'the image stopped with the exit code ' << exitCode asString ]
							  ifNotNil: [ stream << 'the run was interrupted by ' << brokenText ] ].
			  self runningTest ifNotNil: [ :test | stream << ' while ' << test name << ' was running' ] ifNil: [
					  stream << ' between two tests, after '.
					  results size printOn: stream.
					  stream << ' of '.
					  order size printOn: stream ] ]
]

{ #category : 'accessing' }
TOLog >> resultOf: aTest [
	"Answer nil when the test did not end."

	^ results at: (order tests identityIndexOf: aTest) ifAbsent: [ nil ]
]

{ #category : 'accessing' }
TOLog >> runningTest [
	"Answer the test that was running when the run stopped, or nil."

	^ runningNumber ifNotNil: [ order tests at: runningNumber ]
]

{ #category : 'accessing' }
TOLog >> sights [
	"Answer, for each suite, what its tests saw of the world around them. A sight is empty when the plan did not ask for it."

	^ sights
]

{ #category : 'accessing' }
TOLog >> state [
	"Answer the text of the state of the image that the run wrote, if its plan asked for it."

	^ state
]

{ #category : 'accessing' }
TOLog >> verdictExpecting: aResult [
	"The verdict is about the last test only. It needs the end of the log, because the details of a failure are written there."

	| victim |
	victim := order victim.
	(self isMissing: victim) ifTrue: [ ^ TOVerdict broke: 'the image has no test ' , victim name ].
	isDone ifFalse: [ ^ TOVerdict broke: self reasonOfBreak ].
	^ TOVerdict of: (self resultOf: victim) expecting: aResult
]

{ #category : 'accessing' }
TOLog >> vmVersion [

	^ vmVersion
]
