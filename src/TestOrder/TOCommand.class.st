"
I am the command `testorder` of the command line. My subclasses are its subcommands; without one of them, I print the help.

	pharo Tools.image testorder record --image Pharo.image --packages 'Kernel-Tests,Collections-.*' --run all.run
	pharo Tools.image testorder find --image Pharo.image --run all.run --victim 'FooTest>>#testBar' --report report.md

In Pharo 13 the command needs the word `clap` before it. `Tools.image` is the image that has TestOrder. `--image` is the image to explain: it is only copied.

A relative path starts at the folder where the command was typed.
"
Class {
	#name : 'TOCommand',
	#superclass : 'ClapApplication',
	#category : 'TestOrder-Use',
	#package : 'TestOrder',
	#tag : 'Use'
}

{ #category : 'specifications' }
TOCommand class >> commandSpecification [

	<commandline>
	^ (ClapCommandSpec id: #testorder)
		  commandClass: self;
		  addHelp;
		  description: 'Find what makes an SUnit test fail: earlier tests, or something around it';
		  addSubcommand: TORecordCommand specification;
		  addSubcommand: TOImportCommand specification;
		  addSubcommand: TOFindCommand specification;
		  addSubcommand: TOCauseCommand specification;
		  addSubcommand: TOShakeCommand specification;
		  yourself
]

{ #category : 'specifications' }
TOCommand class >> specificationNamed: aSymbol [

	^ (self specificationWithoutRunNamed: aSymbol)
		  addFlagWithPositional: #run description: 'The file that holds the run';
		  yourself
]

{ #category : 'specifications' }
TOCommand class >> specificationWithoutRunNamed: aSymbol [
	"Every subcommand starts images."

	^ (ClapCommandSpec id: aSymbol)
		  commandClass: self;
		  addHelp;
		  addFlagWithPositional: #image description: 'The image to use. It is copied, never changed';
		  addFlagWithPositional: #vm description: 'The virtual machine of this image, by default the one that runs now';
		  addFlagWithPositional: #limit description: 'The time in seconds that one run may take, 600 by default';
		  addFlagWithPositional: #folder
		  description: 'The folder where the copies are made, by default one in the folder for temporary files';
		  yourself
]

{ #category : 'execution' }
TOCommand >> check: anOutputFile differsFrom: anotherOutputFile [
	"Each of them is nil when its option is not given."

	(anOutputFile isNotNil and: [ anotherOutputFile isNotNil and: [ anOutputFile file = anotherOutputFile file ] ]) ifTrue: [
		TOError signal: 'The report and the snippet need two files' ]
]

{ #category : 'execution' }
TOCommand >> execute [
	"Every error that a user can cause has a text for the user, which Clap prints. The others keep their stack. The image quits at once when I ask for it, so I leave the handler first: then the copies are deleted."

	| failure |
	failure := [
		           self run.
		           nil ]
		           on: TOError , FileException
		           do: [ :error | error return: error messageText ].
	failure ifNotNil: [ self context exitFailure: failure ]
]

{ #category : 'options' }
TOCommand >> existingFileAt: aSymbol [

	| file |
	file := self fileAt: aSymbol.
	file exists ifFalse: [ TOError signal: 'There is no file ' , file fullName ].
	^ file
]

{ #category : 'options' }
TOCommand >> fileAt: aSymbol [

	^ self fileAt: aSymbol ifAbsent: [ self option: aSymbol ]
]

{ #category : 'options' }
TOCommand >> fileAt: aSymbol ifAbsent: aBlock [
	"A path starts at the folder of the shell. For Pharo it would be the folder of the image."

	^ self folderOfTheShell asFileReference resolve: (self option: aSymbol ifAbsent: [ ^ aBlock value ])
]

{ #category : 'private' }
TOCommand >> folderOfTheShell [
	"The variable PWD can be there on Windows too, but it is the one of an older shell then."

	^ TOWindows isActive
		  ifTrue: [ TOWindows current workingDirectory ]
		  ifFalse: [ OSEnvironment current at: 'PWD' ifAbsent: [ FileSystem disk workingDirectoryPath pathString ] ]
]

{ #category : 'options' }
TOCommand >> number: aSymbol ifAbsent: aBlock [

	| text |
	text := self option: aSymbol ifAbsent: [ ^ aBlock value ].
	^ (text isNotEmpty and: [ text allSatisfy: [ :each | each isDigit ] ])
		  ifTrue: [ text asInteger ]
		  ifFalse: [
				  TOError signal: ('The option --{1} needs a number, not {2}' format: {
							   aSymbol.
							   text }) ]
]

{ #category : 'options' }
TOCommand >> option: aSymbol [

	^ self option: aSymbol ifAbsent: [ TOError signal: ('The option --{1} is missing' format: { aSymbol }) ]
]

{ #category : 'options' }
TOCommand >> option: aSymbol ifAbsent: aBlock [

	self positional: aSymbol ifPresent: [ :given | given ifNotNil: [ ^ given ] ].
	^ aBlock value
]

{ #category : 'options' }
TOCommand >> outputAt: aSymbol for: aClass [
	"Answer the file that this option names, or nil without the option. I check it now, before the long work, and it is checked again when it is written."

	| output |
	output := aClass outputAt: (self fileAt: aSymbol ifAbsent: [ ^ nil ]).
	output check.
	^ output
]

{ #category : 'execution' }
TOCommand >> print: aString [

	self outputStreamDo: [ :stream |
			stream
				nextPutAll: aString asString;
				lf;
				flush ]
]

{ #category : 'execution' }
TOCommand >> print: aString names: names [

	names ifNotEmpty: [
			self print: aString.
			names do: [ :each | self print: String tab , each ] ]
]

{ #category : 'options' }
TOCommand >> replayer [

	| replayer |
	replayer := TOReplayer image: (self existingFileAt: #image).
	(self fileAt: #vm ifAbsent: [ nil ]) ifNotNil: [ :file | replayer vm: file ].
	(self fileAt: #folder ifAbsent: [ nil ]) ifNotNil: [ :file | replayer parent: file ].
	^ replayer
		  limit: (self number: #limit ifAbsent: [ 600 ]);
		  yourself
]

{ #category : 'execution' }
TOCommand >> run [

	self printHelp
]

{ #category : 'options' }
TOCommand >> runOutput [
	"Answer the file for the run that the command makes. The option is required."

	self fileAt: #run.
	^ self outputAt: #run for: TORun
]

{ #category : 'execution' }
TOCommand >> write: aString to: anOutputFile [

	anOutputFile write: [ :stream | stream << aString ].
	self print: 'Wrote ' , anOutputFile file fullName
]

{ #category : 'execution' }
TOCommand >> writeReport: aReport to: anOutputFile [
	"Without a file, the report goes to the console."

	anOutputFile ifNil: [ self print: aReport contents ] ifNotNil: [ self write: aReport contents to: anOutputFile ]
]

{ #category : 'execution' }
TOCommand >> writeRunOf: aRecorder to: anOutputFile from: aRun [

	anOutputFile write: [ :stream | (TORunFormat on: stream) write: aRun ].
	self print: ('{1} tests in {2} suites' format: {
				 aRun order size.
				 aRun order suites size }).
	self print: 'The image does not have these, which were left out:' names: aRecorder missing.
	self
		print: 'The build left no report of these packages, so the image gave the order of their tests:'
		names: aRecorder packagesWithoutReport.
	aRun failures do: [ :each |
			self print: ('{1}: {2}' format: {
						 (aRun resultOf: each) outcome.
						 each name }) ].
	aRun isInterrupted ifTrue: [ self context exitFailure: 'The run did not come to its end: ' , aRun interruption ].
	aRun order tests ifEmpty: [ self context exitFailure: 'The run has no test' ]
]
