"
I am an image on the disk that has the planted cases. The tests replay their orders in copies of it.

	TOPlantedImage current imageFile

I start from the file of the image that runs the tests, because this one can hold changes that were not saved. I load the packages of the planted cases in a copy, as the running image has them, and save the copy. The file itself is only read.
"
Class {
	#name : 'TOPlantedImage',
	#superclass : 'TestResource',
	#instVars : [
		'folder',
		'tests'
	],
	#category : 'TestOrder-Tests-Images',
	#package : 'TestOrder-Tests',
	#tag : 'Images'
}

{ #category : 'private' }
TOPlantedImage >> copyImage [

	| origin |
	origin := Smalltalk imageFile asFileReference.
	origin copyTo: self imageFile.
	origin withoutExtension , 'changes' copyTo: folder / 'planted.changes'.
	origin parent children
		select: [ :each | each extension = 'sources' or: [ each basename = 'pharo.version' ] ]
		thenDo: [ :each | each copyTo: folder / each basename ]
]

{ #category : 'accessing' }
TOPlantedImage >> flakyPackageName [

	^ 'TestOrder-Flaky'
]

{ #category : 'accessing' }
TOPlantedImage >> imageFile [

	^ folder / 'planted.image'
]

{ #category : 'private' }
TOPlantedImage >> loadPackages [
	"The command runs in the background, because a call that waits for it would stop this whole image."

	| status limit |
	status := folder / 'status'.
	TOWindows isActive
		ifTrue: [ self startWindowsLoadInto: status ]
		ifFalse: [ self startUnixLoadInto: status ].
	limit := DateAndTime now + 2 minutes.
	[ status exists ] whileFalse: [
			DateAndTime now > limit ifTrue: [ self error: 'The planted cases were not loaded in two minutes' ].
			(Delay forMilliseconds: 50) wait ].
	status contents trimBoth = '0' ifFalse: [ self error: 'The planted cases were not loaded: ' , (folder / 'output.txt') contents ]
]

{ #category : 'accessing' }
TOPlantedImage >> packageNames [
	"What the copy of the image needs."

	^ self plantedPackageNames copyWith: self flakyPackageName
]

{ #category : 'accessing' }
TOPlantedImage >> plantedPackageNames [

	^ #( 'TestOrder-Planted' 'TestOrder-Planted-Elsewhere' )
]

{ #category : 'accessing' }
TOPlantedImage >> replayer [

	^ (TOReplayer image: self imageFile)
		  workers: (OSEnvironment current at: 'TESTORDER_WORKERS' ifAbsent: [ '4' ]) asInteger;
		  limit: 120;
		  yourself
]

{ #category : 'running' }
TOPlantedImage >> setUp [
	"The copies of the image get the variable: see TOPlantedVariableTest."

	super setUp.
	OSEnvironment current at: 'PLANTED_FOLDERS' put: 'first:second'.
	folder := FileLocator temp asFileReference / ('testorder-planted-' , (UUID new asString first: 8)).
	folder ensureCreateDirectory.
	self copyImage.
	self packageNames do: [ :each | self writePackage: each ].
	folder / 'load.st' writeStreamDo: [ :stream | self writeScriptOn: stream ].
	self loadPackages
]

{ #category : 'private' }
TOPlantedImage >> startUnixLoadInto: aFile [

	LibC runCommand:
		('("{1}" --headless "{2}" st --no-source --save --quit "{3}" > "{4}" 2>&1 < /dev/null; echo $? > "{5}.new"; mv "{5}.new" "{5}") > /dev/null 2>&1 &'
			 format: {
					 Smalltalk vm fullPath.
					 self imageFile fullName.
					 (folder / 'load.st') fullName.
					 (folder / 'output.txt') fullName.
					 aFile fullName })
]

{ #category : 'private' }
TOPlantedImage >> startWindowsLoadInto: aFile [
	"PharoConsole.exe is the virtual machine that a shell waits for."

	TOWindows current run:
		('cmd.exe /s /c "("{1}" --headless "{2}" st --no-source --save --quit "{3}" > "{4}" 2>&1 < NUL && (echo 0) > "{5}.new" || (echo 1) > "{5}.new") & move "{5}.new" "{5}""'
			 format: {
					 (Smalltalk vm fullPath asFileReference parent / 'PharoConsole.exe') fullName.
					 self imageFile fullName.
					 (folder / 'load.st') fullName.
					 (folder / 'output.txt') fullName.
					 aFile fullName })
]

{ #category : 'accessing' }
TOPlantedImage >> suite: aName of: testNames [

	^ TOSuite named: aName tests: (testNames collect: [ :each | self testNamed: each ])
]

{ #category : 'running' }
TOPlantedImage >> tearDown [

	OSEnvironment current removeKey: 'PLANTED_FOLDERS'.
	folder ifNotNil: [ folder ensureDeleteAll ].
	super tearDown
]

{ #category : 'accessing' }
TOPlantedImage >> testNamed: aName [

	^ self tests detect: [ :each | each name = aName ]
]

{ #category : 'accessing' }
TOPlantedImage >> tests [
	"Answer the tests of the planted cases, as the image names them. They are not run."

	^ tests ifNil: [ tests := ((TORecorder on: self replayer) orderOfPackages: self plantedPackageNames) tests ]
]

{ #category : 'private' }
TOPlantedImage >> writePackage: aName [
	"The version of Monticello that writes the file is the one that reads it."

	| package version |
	package := MCPackage named: aName.
	version := MCVersion
		           package: package
		           info: (MCVersionInfo
				            name: aName , '-tests.1'
				            id: UUID new
				            message: 'for the tests'
				            date: Date today
				            time: Time now
				            ancestors: #(  ))
		           snapshot: package snapshot.
	folder / (aName , '.mcz') binaryWriteStreamDo: [ :stream | version fileOutOn: stream ]
]

{ #category : 'private' }
TOPlantedImage >> writeScriptOn: aStream [
	"Install the snapshot itself. To load the version would open a dialog when the image has changes in the package. The reader comes back to its stream when the version loads, so the stream must not be closed.
	The packages come first: without them, `TestOrder-Planted-Elsewhere` would become a tag of `TestOrder-Planted`."

	self packageNames do: [ :each |
			aStream
				<< ('Object packageOrganizer ensurePackage: {1}.' format: { each printString });
				lf ].
	self packageNames do: [ :each |
			aStream
			<<
				('(MCMczReader versionFromStream: ({1} asFileReference binaryReadStreamDo: [ :stream | stream upToEnd ]) readStream) snapshot install.'
					 format: { (folder / (each , '.mcz')) fullName printString }).
			aStream lf ]
]
