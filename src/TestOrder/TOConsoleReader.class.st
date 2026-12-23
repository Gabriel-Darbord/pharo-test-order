"
I read the console of a build of a Pharo CI: which packages ran, in which order, with which seeds.

	reader := TOConsoleReader readFrom: 'consoleText' asFileReference.
	reader packages

The runner writes one line for each package:

	Beginning to run tests of Collections-Tests with random seed 3975325333787923

A build runs the tests on several platforms at the same time, and their lines are mixed. One run uses one seed for all its packages, so the seed tells the lines of one run from the others. Pharo's CI also runs some packages alone, in small images. I take the run with the most packages, and the first of these when some have the same number: `seed:` chooses another one.

The console does not tell the order of the tests inside a package. TOJUnitReader reads it from the reports of the build, and without them TORecorder asks an image.
"
Class {
	#name : 'TOConsoleReader',
	#superclass : 'Object',
	#instVars : [
		'runs',
		'deprecationsAsErrors',
		'seed'
	],
	#category : 'TestOrder-Record',
	#package : 'TestOrder',
	#tag : 'Record'
}

{ #category : 'instance creation' }
TOConsoleReader class >> on: aString [

	^ self new
		  read: aString readStream;
		  yourself
]

{ #category : 'instance creation' }
TOConsoleReader class >> readFrom: aFileReference [
	"The console of a build has bytes of several encodings, and the lines that I read are ASCII, so I read bytes."

	aFileReference exists ifFalse: [ TOError signal: 'There is no file ' , aFileReference fullName ].
	^ aFileReference binaryReadStreamDo: [ :stream | self on: stream upToEnd asString ]
]

{ #category : 'private' }
TOConsoleReader >> beginning [

	^ 'Beginning to run tests of '
]

{ #category : 'accessing' }
TOConsoleReader >> deprecationsAsErrors [

	^ deprecationsAsErrors
]

{ #category : 'initialization' }
TOConsoleReader >> initialize [

	super initialize.
	runs := OrderedDictionary new.
	deprecationsAsErrors := false
]

{ #category : 'accessing' }
TOConsoleReader >> packages [

	^ (runs at: self seed) asArray
]

{ #category : 'accessing' }
TOConsoleReader >> packagesOf: aSeed [

	^ (runs at: aSeed) asArray
]

{ #category : 'reading' }
TOConsoleReader >> read: aStream [

	[ aStream atEnd ] whileFalse: [ self readLine: aStream nextLine ].
	runs ifEmpty: [ TOError signal: 'The console has no line "Beginning to run tests of ... with random seed ..."' ]
]

{ #category : 'reading' }
TOConsoleReader >> readLine: aLine [
	"The option is on the command line, which the console shows. All the runs of a build have the same one."

	| start middle number |
	(aLine includesSubstring: '--deprecations-as-errors') ifTrue: [ deprecationsAsErrors := true ].
	start := aLine findString: self beginning.
	start = 0 ifTrue: [ ^ self ].
	start := start + self beginning size.
	middle := aLine findString: self seedText startingAt: start.
	middle = 0 ifTrue: [ ^ self ].
	number := (aLine allButFirst: middle + self seedText size - 1) trimBoth.
	number isAllDigits ifFalse: [ ^ self ].
	(runs at: number asInteger ifAbsentPut: [ OrderedCollection new ]) add: (aLine copyFrom: start to: middle - 1)
]

{ #category : 'accessing' }
TOConsoleReader >> seed [

	^ seed ifNil: [
			  | most |
			  most := runs values max: [ :each | each size ].
			  runs keys detect: [ :each | (runs at: each) size = most ] ]
]

{ #category : 'accessing' }
TOConsoleReader >> seed: anInteger [

	(runs includesKey: anInteger) ifFalse: [ TOError signal: 'The console has no run with the seed ' , anInteger asString ].
	seed := anInteger
]

{ #category : 'private' }
TOConsoleReader >> seedText [

	^ ' with random seed '
]

{ #category : 'accessing' }
TOConsoleReader >> seeds [
	"The seeds of all the runs, in the order in which they began."

	^ runs keys asArray
]
