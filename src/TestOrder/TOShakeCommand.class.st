"
I am the subcommand `shake`. I run the tests of packages, change one thing around each of them, and list the tests that then fail.

	pharo Tools.image testorder shake --image Pharo.image --packages 'Zinc-Tests' --workers 2 --report shake.md --details reports

With `--details`, I write a report for each of these tests into this folder, with the code that makes it fail.
I exit with an error when there is such a test, so that a CI job can run me once a week.
"
Class {
	#name : 'TOShakeCommand',
	#superclass : 'TOCommand',
	#category : 'TestOrder-Use',
	#package : 'TestOrder',
	#tag : 'Use'
}

{ #category : 'specifications' }
TOShakeCommand class >> specification [

	^ (self specificationWithoutRunNamed: #shake)
		  description: 'Find the tests of packages that fail when one thing around them changes, and write a report';
		  addFlagWithPositional: #packages
		  description: 'The names of the packages, with commas between them. A name can be a regular expression';
		  addFlagWithPositional: #workers description: 'How many images may run at once, 1 by default';
		  addFlagWithPositional: #repeat description: 'How many times a run is repeated to be sure of a cause, 5 by default';
		  addFlagWithPositional: #without
		  description: 'What not to change, with commas between the words: ' , (', ' join: (TOChange kinds collect: [ :each | each kind ]));
		  addFlagWithPositional: #report description: 'The file for the report, by default the console';
		  addFlagWithPositional: #details description: 'The folder for one more report about each test that was found';
		  yourself
]

{ #category : 'execution' }
TOShakeCommand >> fileNamesOf: tests [
	"Two tests can have the same name for a file, and some file systems do not tell capital letters from small ones. The number that a name then gets does not depend on what I find."

	| taken |
	taken := Set new.
	^ tests asArray collect: [ :each |
			  | name number |
			  name := each nameForFile.
			  number := 1.
			  [ taken includes: name asLowercase ] whileTrue: [
					  number := number + 1.
					  name := '{1}-{2}' format: {
							          each nameForFile.
							          number } ].
			  taken add: name asLowercase.
			  name ]
]

{ #category : 'execution' }
TOShakeCommand >> kinds [

	| words unknown |
	words := ($, split: (self option: #without ifAbsent: [ '' ])) collect: [ :each | each trimBoth ] as: OrderedCollection.
	unknown := (words copyWithout: '') copyWithoutAll: (TOChange kinds collect: [ :each | each kind ]).
	unknown ifNotEmpty: [
			TOError signal: 'The option --without does not know ' , (', ' join: unknown) ].
	^ TOChange kinds reject: [ :each | words includes: each kind ]
]

{ #category : 'execution' }
TOShakeCommand >> outputsForDetailsOf: anOrder [
	"Answer each test with the file for its report, or nothing without the option."

	| folder |
	folder := self fileAt: #details ifAbsent: [ ^ #(  ) ].
	folder isFile ifTrue: [ TOError signal: folder fullName , ' is a file, and --details needs a folder' ].
	folder ensureCreateDirectory.
	^ anOrder tests asArray with: (self fileNamesOf: anOrder tests) collect: [ :test :name |
			  | output |
			  output := TOCauseReport outputAt: folder / (name , '.md').
			  output check.
			  test -> output ]
]

{ #category : 'execution' }
TOShakeCommand >> run [
	"The tests tell which files the details can have. So I check these files as soon as the image has listed its tests, before the long work. The report is written first, so nothing that goes wrong with the details can lose it."

	| replayer shake report order details |
	replayer := self replayer
		            workers: (self number: #workers ifAbsent: [ 1 ]);
		            yourself.
	shake := TOShake on: replayer.
	shake
		repeats: (self number: #repeat ifAbsent: [ 5 ]);
		kinds: self kinds;
		logTo: [ :text | self print: text ].
	report := self outputAt: #report for: TOShakeReport.
	order := (TORecorder on: replayer) orderOfPackages: (($, split: (self option: #packages)) collect: [ :each | each trimBoth ]).
	details := self outputsForDetailsOf: order.
	shake shake: order.
	self writeReport: (TOShakeReport on: shake) to: report.
	self writeDetailsOf: shake to: details.
	order tests ifEmpty: [ ^ self context exitFailure: 'The packages have no test' ].
	shake findings ifNotEmpty: [
		self context exitFailure: ('{1} tests fail when one thing around them changes' format: { shake foundCount }) ]
]

{ #category : 'execution' }
TOShakeCommand >> writeDetailsOf: aShake to: outputs [
	"A search has a copy of the test."

	outputs ifEmpty: [ ^ self ].
	aShake findings do: [ :search |
		self writeReport: (TOCauseReport on: search) to: (outputs detect: [ :each | each key isSameTestAs: search victim ]) value ]
]
