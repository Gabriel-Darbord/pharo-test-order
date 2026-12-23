"
I am the subcommand `find`. I search which tests of a run make the victim fail, and write a report.

	pharo Tools.image testorder find --image Pharo.image --run all.run --victim 'FooTest>>#testBar' --workers 4 --report report.md --snippet snippet.st

Without `--victim`, the run must have one failure only. The files to write are checked before the search, which can be long. The steps are printed as they end. I exit with an error when I found no list, and when the snippet does not reproduce the failure. Such a snippet is not written.

"
Class {
	#name : 'TOFindCommand',
	#superclass : 'TOCommand',
	#category : 'TestOrder-Use',
	#package : 'TestOrder',
	#tag : 'Use'
}

{ #category : 'specifications' }
TOFindCommand class >> specification [

	^ (self specificationNamed: #find)
		  description: 'Find which earlier tests of a run make a test fail, and write a report';
		  addFlagWithPositional: #victim description: 'The test that fails, such as FooTest>>#testBar';
		  addFlagWithPositional: #workers description: 'How many images may run at once, 1 by default';
		  addFlagWithPositional: #repeat description: 'How many times a run is repeated to know that it is stable, 10 by default';
		  addFlagWithPositional: #hiders
		  description: 'How many tests that hide the failure to look for, 5 by default. 0 leaves this step out';
		  addFlagWithPositional: #report description: 'The file for the report, by default the console';
		  addFlagWithPositional: #snippet description: 'The file for the code that reproduces the failure';
		  yourself
]

{ #category : 'execution' }
TOFindCommand >> investigation [

	| run |
	run := TORun readFrom: (self existingFileAt: #run).
	^ (TOInvestigation run: run victim: (self victimOf: run) replayer: (self replayer
				    workers: (self number: #workers ifAbsent: [ 1 ]);
				    yourself))
		  repeats: (self number: #repeat ifAbsent: [ 10 ]);
		  hiderLimit: (self number: #hiders ifAbsent: [ 5 ]);
		  logTo: [ :text | self print: text ];
		  yourself
]

{ #category : 'execution' }
TOFindCommand >> run [

	| investigation report snippet |
	investigation := self investigation.
	report := self outputAt: #report for: TOReport.
	snippet := self outputAt: #snippet for: TOSnippet.
	(report isNotNil and: [ snippet isNotNil and: [ report file = snippet file ] ]) ifTrue: [
		TOError signal: 'The report and the snippet need two files' ].
	investigation investigate.
	self writeReportOf: investigation to: report.
	investigation isFound ifFalse: [ ^ self context exitFailure: 'No list of tests was found' ].
	snippet ifNil: [ ^ self ].
	investigation snippetFails ifFalse: [
		^ self context exitFailure: 'The snippet was not written, because the victim does not fail in the same way when it runs' ].
	self write: investigation snippet source to: snippet
]

{ #category : 'execution' }
TOFindCommand >> victimOf: aRun [

	^ self option: #victim ifAbsent: [
			  | failures |
			  failures := aRun failures.
			  failures ifEmpty: [ TOError signal: 'The run has no failure. Name the test to explain with --victim' ].
			  failures size = 1 ifFalse: [
					  TOError signal: ('The run has {1} failures. Name one with --victim: {2}' format: {
								   failures size.
								   (', ' join: (failures collect: [ :each | each name ])) }) ].
			  failures first name ]
]

{ #category : 'execution' }
TOFindCommand >> write: aString to: anOutputFile [

	anOutputFile write: [ :stream | stream << aString ].
	self print: 'Wrote ' , anOutputFile file fullName
]

{ #category : 'execution' }
TOFindCommand >> writeReportOf: anInvestigation to: anOutputFile [
	"Without a file, the report goes to the console."

	| report |
	report := TOReport on: anInvestigation.
	anOutputFile ifNil: [ self print: report contents ] ifNotNil: [ self write: report contents to: anOutputFile ]
]
