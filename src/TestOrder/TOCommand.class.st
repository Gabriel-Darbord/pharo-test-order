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
		  description: 'Find which earlier tests make an SUnit test fail';
		  addSubcommand: TORecordCommand specification;
		  addSubcommand: TOImportCommand specification;
		  addSubcommand: TOFindCommand specification;
		  yourself
]

{ #category : 'specifications' }
TOCommand class >> specificationNamed: aSymbol [
	"Every subcommand starts images."

	^ (ClapCommandSpec id: aSymbol)
		  commandClass: self;
		  addHelp;
		  addFlagWithPositional: #image description: 'The image to use. It is copied, never changed';
		  addFlagWithPositional: #vm description: 'The virtual machine of this image, by default the one that runs now';
		  addFlagWithPositional: #limit description: 'The time in seconds that one run may take, 600 by default';
		  addFlagWithPositional: #folder
		  description: 'The folder where the copies are made, by default one in the folder for temporary files';
		  addFlagWithPositional: #run description: 'The file that holds the run';
		  yourself
]

{ #category : 'execution' }
TOCommand >> execute [
	"Every error that a user can cause has a text for the user. The others keep their stack."

	[ self run ]
		on: TOError , FileException
		do: [ :error | self exitFailure: error messageText ]
]

{ #category : 'options' }
TOCommand >> existingFileAt: aSymbol [

	| file |
	file := self fileAt: aSymbol.
	file exists ifFalse: [ TOError signal: 'There is no file ' , file fullName ].
	^ file
]

{ #category : 'execution' }
TOCommand >> exitFailure: aString [
	"The status alone says nothing to the user."

	self print: aString.
	self context exitFailure: aString
]

{ #category : 'options' }
TOCommand >> fileAt: aSymbol [

	^ self fileAt: aSymbol ifAbsent: [ self option: aSymbol ]
]

{ #category : 'options' }
TOCommand >> fileAt: aSymbol ifAbsent: aBlock [
	"A path starts at the folder of the shell. For Pharo it would be the folder of the image."

	| folder |
	folder := OSEnvironment current at: 'PWD' ifAbsent: [ FileSystem disk workingDirectoryPath pathString ].
	^ folder asFileReference resolve: (self option: aSymbol ifAbsent: [ ^ aBlock value ])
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

{ #category : 'execution' }
TOCommand >> print: aString [

	self outputStreamDo: [ :stream |
			stream
				nextPutAll: aString asString;
				lf;
				flush ]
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

{ #category : 'execution' }
TOCommand >> writeRun: aRun missing: names [

	aRun writeTo: (self fileAt: #run).
	self print: ('{1} tests in {2} suites' format: {
				 aRun order size.
				 aRun order suites size }).
	names ifNotEmpty: [ self print: ('{1} tests or packages are not in the image and were left out' format: { names size }) ].
	aRun failures do: [ :each |
			self print: ('{1}: {2}' format: {
						 (aRun resultOf: each) outcome.
						 each name }) ]
]
