"
I am the subcommand `cause`. I search what makes a test fail only sometimes: the clock, the collector, a file and so on, and write a report.

	pharo Tools.image testorder cause --image Pharo.image --test 'FooTest>>#testBar' --workers 2 --report report.md --snippet snippet.st

The test runs alone. With `--run`, all the tests that ran before it in this run come first each time, and the failure to explain is the one of the run.
I exit with an error when I found no cause, and when the snippet does not decide each time. Such a snippet is not written.
"
Class {
	#name : 'TOCauseCommand',
	#superclass : 'TOCommand',
	#category : 'TestOrder-Use',
	#package : 'TestOrder',
	#tag : 'Use'
}

{ #category : 'specifications' }
TOCauseCommand class >> specification [

	^ (self specificationNamed: #cause)
		  description: 'Find what makes a test fail only sometimes, such as the clock or the garbage collector, and write a report';
		  addFlagWithPositional: #test description: 'The test to explain, such as FooTest>>#testBar';
		  addFlagWithPositional: #workers description: 'How many images may run at once, 1 by default';
		  addFlagWithPositional: #repeat description: 'How many times a run is repeated to know that it is stable, 10 by default';
		  addFlagWithPositional: #report description: 'The file for the report, by default the console';
		  addFlagWithPositional: #snippet description: 'The file for the code with which the test fails each time';
		  yourself
]

{ #category : 'execution' }
TOCauseCommand >> run [

	| search report snippet cause |
	search := self search
		          repeats: (self number: #repeat ifAbsent: [ 10 ]);
		          logTo: [ :text | self print: text ];
		          yourself.
	report := self outputAt: #report for: TOCauseReport.
	snippet := self outputAt: #snippet for: TOCauseSnippet.
	self check: report differsFrom: snippet.
	search search.
	self writeReport: (TOCauseReport on: search) to: report.
	search isFound ifFalse: [ ^ self context exitFailure: 'No cause was found' ].
	snippet ifNil: [ ^ self ].
	cause := search causes detect: [ :each | search snippetDecides: each ] ifNone: [
		         ^ self context exitFailure: 'The snippet was not written, because it does not decide each time' ].
	self write: (search snippetOf: cause) source to: snippet
]

{ #category : 'execution' }
TOCauseCommand >> search [
	"A run tells which tests came before, and how the test failed."

	| name replayer run |
	name := self option: #test.
	replayer := self replayer
		            workers: (self number: #workers ifAbsent: [ 1 ]);
		            yourself.
	(self option: #run ifAbsent: [ nil ]) ifNil: [
		^ TOCauseSearch test: ((TORecorder on: replayer) testNamed: name) replayer: replayer ].
	run := TORun readFrom: (self existingFileAt: #run).
	^ TOCauseSearch run: run victim: (TOTest named: name) name replayer: replayer
]
