"
I write what an investigation found, as a short text in Markdown.

	(TOReport on: anInvestigation) contents
	(TOReport on: anInvestigation) writeOn: aStream

I say what was replayed and how many times, and I claim no more than that: a list from which no single test can be left out is not always the shortest list possible.
"
Class {
	#name : 'TOReport',
	#superclass : 'Object',
	#instVars : [
		'investigation',
		'stream'
	],
	#category : 'TestOrder-Use',
	#package : 'TestOrder',
	#tag : 'Use'
}

{ #category : 'instance creation' }
TOReport class >> on: anInvestigation [

	^ self new
		  investigation: anInvestigation;
		  yourself
]

{ #category : 'private' }
TOReport >> answer [

	investigation status = #found ifTrue: [ ^ self answerWhenFound ].
	investigation status = #failsAlone ifTrue: [
		^ 'No earlier test is needed: the victim fails in a fresh copy of the image, without any other test.' ].
	investigation status = #notReproduced ifTrue: [
		^ 'The victim passed each time that the whole list was replayed, so there is nothing to reduce. Something else than the order of these tests decides: another version of the code, the machine, time, processes, or a test that this image has not.' ].
	investigation status = #unstable ifTrue: [
		^ 'The same list of tests gave different results. Time or processes decide, and not only the order of the tests. TestOrder cannot explain such a failure, and stops here.' ].
	^ 'The runs did not come to the end of the victim: ' , investigation brokenReason
]

{ #category : 'private' }
TOReport >> answerWhenFound [

	| names |
	names := investigation culprits collect: [ :each | self code: each name ].
	^ (names size = 1
		   ifTrue: [ 'The victim fails when {1} runs before it.' ]
		   ifFalse: [ 'The victim fails when these {2} tests run before it, and each of them is needed: {1}.' ]) format: {
			  (', ' join: names).
			  names size }
]

{ #category : 'private' }
TOReport >> code: aString [
	"A name or a source can hold a back quote, which would end the code too early."

	^ ((aString includes: $`)
		   ifTrue: [ '`` {1} ``' ]
		   ifFalse: [ '`{1}`' ]) format: { aString }
]

{ #category : 'accessing' }
TOReport >> contents [

	^ String streamContents: [ :aStream | self writeOn: aStream ]
]

{ #category : 'private' }
TOReport >> differenceLimit [

	^ 20
]

{ #category : 'accessing' }
TOReport >> investigation: anInvestigation [

	investigation := anInvestigation
]

{ #category : 'private' }
TOReport >> item: aString [

	stream << '- '.
	self line: aString
]

{ #category : 'private' }
TOReport >> line: aString [

	stream
		<< aString;
		lf
]

{ #category : 'private' }
TOReport >> section: aString [

	stream
		lf;
		<< '## '.
	self line: aString.
	stream lf
]

{ #category : 'private' }
TOReport >> textOf: aFailure [

	^ aFailure messageText ifEmpty: [ aFailure exceptionName ] ifNotEmpty: [ :text |
			  '{1}, {2}' format: {
					  aFailure exceptionName.
					  (self code: text lines first) } ]
]

{ #category : 'private' }
TOReport >> title [

	investigation status = #found ifTrue: [ ^ 'fails after other tests' ].
	investigation status = #failsAlone ifTrue: [ ^ 'fails without any other test' ].
	investigation status = #notReproduced ifTrue: [ ^ 'did not fail again' ].
	investigation status = #unstable ifTrue: [ ^ 'does not always give the same result' ].
	^ 'was not reached'
]

{ #category : 'writing' }
TOReport >> writeAnswer [

	self section: 'Answer'.
	self line: self answer
]

{ #category : 'writing' }
TOReport >> writeCounts [

	self section: 'What was checked'.
	investigation whole ifNotNil: [ :tally | self item: ('The whole list, up to the victim: the victim {1}.' format: { tally }) ].
	investigation alone ifNotNil: [ :tally | self item: ('The victim alone: it {1}.' format: { tally }) ].
	self item: ('{1} runs in all, each in a fresh copy of the image.' format: { investigation oracle count }).
	investigation isFound ifTrue: [
			self item:
				'No single test can be left out of the list: this was tried for each test. It is not proved that the list is the shortest one possible, because not all the other lists were tried.' ]
]

{ #category : 'writing' }
TOReport >> writeExplanation: anExplanation [

	| others |
	self line: ('After {1}, {2} things in the image are not as they are without it.' format: {
				 (self code: anExplanation culprit name).
				 anExplanation differences size }).
	stream lf.
	anExplanation isDecided
		ifTrue: [
				self line:
					('This decides. When only this is undone, right before the victim, the victim {1}:' format: { anExplanation undone }).
				stream lf.
				anExplanation deciding do: [ :each | self item: each description ] ]
		ifFalse: [
				self line:
					'None of them could be shown to decide: the victim does not pass when all those that can be undone are undone. The reason can be an object that no variable holds, a file, or a change that cannot be undone alone.' ].
	others := anExplanation differences copyWithoutAll: anExplanation deciding.
	others ifEmpty: [ ^ self ].
	stream lf.
	self line: ((others size > self differenceLimit
			  ifTrue: [ 'The other differences, the first {1} of {2}:' ]
			  ifFalse: [ 'The other differences:' ]) format: {
				 self differenceLimit.
				 others size }).
	stream lf.
	(others first: (self differenceLimit min: others size)) do: [ :each | self item: each description ]
]

{ #category : 'writing' }
TOReport >> writeExplanations [

	investigation explanations ifEmpty: [ ^ self ].
	self section: 'What the culprit left changed'.
	investigation explanations do: [ :each | self writeExplanation: each ] separatedBy: [ stream lf ]
]

{ #category : 'writing' }
TOReport >> writeHiders [

	investigation hiders ifEmpty: [ ^ self ].
	self section: 'Tests that hide the failure'.
	self line: 'With one of these added to the list, the victim passes. A run that has it in this place does not show the failure.'.
	stream lf.
	investigation hiders do: [ :each |
			self item: ('{1}, {2}' format: {
						 (' with ' join: (each value collect: [ :test | self code: test name ])).
						 each key }) ].
	stream lf.
	self line:
		'The tests of the same suites were added all together first, and then fewer and fewer. A test whose effect another one takes back is not found this way.'.
	investigation hasAllHiders ifFalse: [ self line: 'The search stopped after the first ones that it found: there can be more.' ]
]

{ #category : 'writing' }
TOReport >> writeList [

	self section: (investigation isFound
			 ifTrue: [ 'The shortest list found' ]
			 ifFalse: [ 'The last list, which is not certain' ]).
	investigation finalOrder suites do: [ :suite |
			self line: suite name , ':'.
			stream lf.
			suite tests do: [ :each |
					self item: ((each == investigation victim
							  ifTrue: [ '{1} (the victim)' ]
							  ifFalse: [ '{1}' ]) format: { (self code: each name) }) ].
			stream lf ].
	self line: ('With this list, the victim {1}.' format: { investigation final }).
	stream lf.
	investigation culprits with: investigation leftOut do: [ :culprit :tally |
			self item: ('Without {1}, the victim {2}.' format: {
						 (self code: culprit name).
						 tally }) ]
]

{ #category : 'writing' }
TOReport >> writeMissing [

	| missing |
	missing := investigation oracle missing.
	missing ifEmpty: [ ^ self ].
	self section: 'Tests that were left out'.
	self line: 'The image has not these tests of the run, so they were not replayed:'.
	stream lf.
	(missing collect: [ :each | each name ] as: Array) sorted do: [ :each | self item: (self code: each) ]
]

{ #category : 'writing' }
TOReport >> writeOn: aStream [

	stream := aStream.
	self writeTitle.
	self writeRun.
	self writeAnswer.
	investigation final ifNotNil: [ self writeList ].
	self writeCounts.
	investigation isFound ifTrue: [
			self writeExplanations.
			self writeHiders.
			self writeSnippet ].
	self writeMissing
]

{ #category : 'writing' }
TOReport >> writeRun [
	"A run that was written by hand has no origin, image and VM."

	| run |
	run := investigation run.
	run imageVersion ifNotEmpty: [ :text | self item: 'Image: ' , text ].
	run vmVersion ifNotEmpty: [ :text | self item: 'Virtual machine: ' , text ].
	run origin ifNotEmpty: [ :text | self item: 'Run: ' , text ].
	self item: ('Order: {1} tests, the victim is the last one' format: { (run orderUntil: investigation victim) size }).
	investigation failure ifNotNil: [ :failure |
			self item: 'Failure: ' , (self textOf: failure).
			failure assertion ifNotEmpty: [ :assertion | self item: 'Assertion: ' , (self code: assertion) ] ]
]

{ #category : 'writing' }
TOReport >> writeSnippet [

	self section: 'Reproduce it'.
	self line: 'This code needs only SUnit and the tests.'.
	self line: (investigation snippetFails
			 ifTrue: [ 'It was run in a fresh copy of the image, where the victim failed in the same way.' ]
			 ifFalse: [
			 'It was run in a fresh copy of the image, where the victim did not fail in the same way: use the list above instead.' ]).
	stream lf.
	self line: '```smalltalk'.
	stream << investigation snippet source.
	self line: '```'
]

{ #category : 'writing' }
TOReport >> writeTitle [

	self line: ('# {1} {2}' format: {
				 (self code: investigation victim name).
				 self title }).
	stream lf
]
