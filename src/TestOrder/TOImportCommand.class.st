"
I am the subcommand `import`. I read what a build of the CI of Pharo left, its console and its JUnit reports, and write the run in a file. I run no test.

	pharo Tools.image testorder import --image Pharo.image --console console.txt --reports reports --run build.run

One of `--console` and `--reports` is enough. The console has the order of the packages, but not the order of the tests inside a package and not their results. I name the packages of the console that have no report, because the image then gives the order of their tests.
"
Class {
	#name : 'TOImportCommand',
	#superclass : 'TOCommand',
	#category : 'TestOrder-Use',
	#package : 'TestOrder',
	#tag : 'Use'
}

{ #category : 'specifications' }
TOImportCommand class >> specification [

	^ (self specificationNamed: #import)
		  description: 'Read the order of the tests from what a build of the CI of Pharo left';
		  addFlagWithPositional: #console description: 'The file that holds the console of the build';
		  addFlagWithPositional: #reports description: 'The folder that holds the JUnit reports of the build';
		  yourself
]

{ #category : 'execution' }
TOImportCommand >> run [

	| recorder output reports run |
	recorder := TORecorder on: self replayer.
	output := self runOutput.
	reports := (self fileAt: #reports ifAbsent: [ nil ]) ifNotNil: [ TOJUnitReader readFrom: (self existingFileAt: #reports) ].
	run := (self fileAt: #console ifAbsent: [ nil ])
		       ifNotNil: [ self runFromConsoleWith: recorder reports: reports ]
		       ifNil: [ recorder runFromReports: (reports ifNil: [ TOError signal: 'Give --console, --reports or both' ]) ].
	self writeRunOf: recorder to: output from: run
]

{ #category : 'execution' }
TOImportCommand >> runFromConsoleWith: aRecorder reports: aJUnitReader [

	| console |
	console := TOConsoleReader readFrom: (self existingFileAt: #console).
	aRecorder deprecationsAsErrors: console deprecationsAsErrors.
	^ aRecorder runFromConsole: console reports: aJUnitReader
]
