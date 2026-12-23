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

{ #category : 'files' }
TOReport class >> outputAt: aFileReference [
	"Answer the file for a report. It replaces only the file of another report."

	^ TOOutputFile at: aFileReference line: 3 is: self thirdLine
]

{ #category : 'files' }
TOReport class >> thirdLine [
	"The first line is the title, and the second one is empty."

	^ 'TestOrder wrote this report.'
]

{ #category : 'private' }
TOReport >> answer [

	| status |
	status := investigation status.
	status = #found ifTrue: [ ^ self answerWhenFound ].
	status = #notConfirmed ifTrue: [ ^ self answerWhenNotConfirmed ].
	status = #failsAlone ifTrue: [
		^ 'No earlier test is needed: the victim fails in the same way in a fresh copy of the image, without any other test.' ].
	status = #notReproduced ifTrue: [ ^ self answerWhenNotReproduced ].
	status = #unstable ifTrue: [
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
TOReport >> answerWhenNotConfirmed [

	^ 'The list below makes the victim fail each time. But without one of its tests the victim does not pass: it fails in another way, or the run breaks. So nothing shows that each of these tests is needed, and TestOrder stops here.'
	  , (investigation alone isAlwaysPass
			   ifTrue: [ '' ]
			   ifFalse: [ ' The victim alone fails too, in another way.' ])
]

{ #category : 'private' }
TOReport >> answerWhenNotReproduced [

	^ investigation whole isAlwaysPass
		  ifTrue: [
			  'The victim passed each time that the whole list was replayed, so there is nothing to reduce. Something else than the order of these tests decides: another version of the code, the machine, time, processes, or a test that this image has not.' ]
		  ifFalse: [
			  'The victim failed each time that the whole list was replayed, but not in the way that the run says, so this is not the failure to explain. Something else than the order of these tests decides, such as another version of the code or the machine.' ]
]

{ #category : 'private' }
TOReport >> code: aString [
	"A name or a source can hold a back quote, which would end the code too early, and a line end."

	| text |
	text := ' ' join: aString lines.
	^ ((text includes: $`)
		   ifTrue: [ '`` {1} ``' ]
		   ifFalse: [ '`{1}`' ]) format: { text }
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
TOReport >> textOfWhole: aTally [
	"The whole list always failed at first, or nothing was searched. It can run once more when hiding tests are added."

	^ ((investigation isFound and: [ aTally isStable not ])
		   ifTrue: [
			   'The whole list, up to the victim: the victim {1}. So the whole list does not always give the same result, but the list above did.' ]
		   ifFalse: [ 'The whole list, up to the victim: the victim {1}.' ]) format: { aTally }
]

{ #category : 'private' }
TOReport >> title [

	| status |
	status := investigation status.
	status = #found ifTrue: [ ^ 'fails after other tests' ].
	status = #notConfirmed ifTrue: [ ^ 'fails after other tests, but the list is not confirmed' ].
	status = #failsAlone ifTrue: [ ^ 'fails without any other test' ].
	status = #notReproduced ifTrue: [
			^ investigation whole isAlwaysPass
				  ifTrue: [ 'did not fail again' ]
				  ifFalse: [ 'does not fail in the way of the run' ] ].
	status = #unstable ifTrue: [ ^ 'does not always give the same result' ].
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
	investigation whole ifNotNil: [ :tally | self item: (self textOfWhole: tally) ].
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
					'None of them could be shown to decide: the victim does not pass when all those that can be undone are undone. The reason can be a change that cannot be undone alone, an object that no variable holds, a file, or something that TestOrder does not see: a very large value beyond its first 50000 objects, what is inside a process, a block or a weak collection, and an object in the place of another one that holds the same.' ].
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

	(investigation hiders isEmpty and: [ investigation unstableHiders isEmpty and: [ investigation unjudged isEmpty ] ]) ifTrue: [
		^ self ].
	self section: 'Tests that hide the failure'.
	investigation hiders ifNotEmpty: [ :hiders |
			self line: 'With one of these added to the list, the victim passes. A run that has it in this place does not show the failure.'.
			self writeHiders: hiders ].
	investigation unstableHiders ifNotEmpty: [ :hiders |
			self line:
				'With one of these added, the victim passed at first, but not each time. So nothing shows that they hide the failure.'.
			self writeHiders: hiders ].
	self line:
		'The tests of each suite of the run were added together, one suite at a time, and then fewer and fewer. A test whose effect another test of its suite takes back is not found this way. Each suite was tried once, so a test that hides the failure only now and then can be missed.'.
	investigation unjudged isEmpty ifFalse: [ ^ self writeUnjudged ].
	investigation hasAllHiders ifFalse: [ self line: 'The search stopped after the first ones that it found: there can be more.' ]
]

{ #category : 'writing' }
TOReport >> writeHiders: hiders [

	stream lf.
	hiders do: [ :each |
			self item: ('{1}, {2}: the victim {3}' format: {
						 (' with ' join: (each tests collect: [ :test | self code: test name ])).
						 each place.
						 each tally }) ].
	stream lf
]

{ #category : 'writing' }
TOReport >> writeList [

	self section: (investigation isFound
			 ifTrue: [ 'The shortest list found' ]
			 ifFalse: [ 'The last list, which is not confirmed' ]).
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
	run interruption ifNotEmpty: [ :text | self item: 'The run did not come to its end: ' , text ].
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
	"See outputAt: on my class side."

	self line: ('# {1} {2}' format: {
				 (self code: investigation victim name).
				 self title }).
	stream lf.
	self line: self class thirdLine.
	stream lf
]

{ #category : 'writing' }
TOReport >> writeUnjudged [

	self line:
		'There can be more: with the tests of these suites, the run broke or the victim failed in another way, so they could not be judged.'.
	stream lf.
	investigation unjudged do: [ :each |
			self item: ('{1}, {2}' format: {
						 (self code: each value).
						 each key }) ]
]
