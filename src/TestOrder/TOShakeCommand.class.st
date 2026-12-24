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
TOShakeCommand >> kinds [

	| words unknown |
	words := ($, split: (self option: #without ifAbsent: [ '' ])) collect: [ :each | each trimBoth ] as: OrderedCollection.
	unknown := (words copyWithout: '') copyWithoutAll: (TOChange kinds collect: [ :each | each kind ]).
	unknown ifNotEmpty: [
			TOError signal: 'The option --without does not know ' , (', ' join: unknown) ].
	^ TOChange kinds reject: [ :each | words includes: each kind ]
]

{ #category : 'execution' }
TOShakeCommand >> run [

	| shake report |
	shake := TOShake on: (self replayer
			          workers: (self number: #workers ifAbsent: [ 1 ]);
			          yourself).
	shake
		repeats: (self number: #repeat ifAbsent: [ 5 ]);
		kinds: self kinds;
		logTo: [ :text | self print: text ].
	report := self outputAt: #report for: TOShakeReport.
	shake shakePackages: (($, split: (self option: #packages)) collect: [ :each | each trimBoth ]).
	self writeDetailsOf: shake.
	self writeReport: (TOShakeReport on: shake) to: report.
	shake order size = 0 ifTrue: [ ^ self context exitFailure: 'The packages have no test' ].
	shake findings ifNotEmpty: [ :found |
			self context exitFailure: ('{1} tests fail when one thing around them changes' format: { found size }) ]
]

{ #category : 'execution' }
TOShakeCommand >> writeDetailsOf: aShake [

	| folder |
	folder := self fileAt: #details ifAbsent: [ ^ self ].
	folder ensureCreateDirectory.
	aShake findings do: [ :each |
			self
				writeReport: (TOCauseReport on: each)
				to: (TOCauseReport outputAt: folder / ('{1}-{2}.md' format: {
							  each victim className.
							  (each victim selector copyReplaceAll: ':' with: '_') })) ]
]
