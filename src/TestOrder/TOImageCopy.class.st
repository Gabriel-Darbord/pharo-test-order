"
I am a fresh copy of an image and its changes file, in a folder of its own, that runs one script and ends.

	copy := TOImageCopy in: 'work/copy-1' asFileReference image: 'Pharo.image' asFileReference vm: vmFile.
	copy start: 'Transcript show: 42' limit: 60.
	copy isFinished.
	copy delete

The image that I copy is only read. The home folder and the folder for temporary files of the copy are in its folder too, so that its settings and its files are not the ones of the user, and so that two copies do not meet.

A shell script makes the copy, starts the virtual machine and stops it at the time limit, so the limit holds even when the image that started me is gone. My two subclasses write it: one for macOS and Linux, one for Windows. `in:image:vm:` takes the one for the system that runs.

`start:limit:` refuses a folder that is already there, and `delete` removes my folder only when I made it.
"
Class {
	#name : 'TOImageCopy',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'imageFile',
		'vmFile',
		'isStarted'
	],
	#category : 'TestOrder-Replay',
	#package : 'TestOrder',
	#tag : 'Replay'
}

{ #category : 'private' }
TOImageCopy class >> classForThisSystem [

	^ TOWindows isActive
		  ifTrue: [ TOWindowsImageCopy ]
		  ifFalse: [ TOUnixImageCopy ]
]

{ #category : 'instance creation' }
TOImageCopy class >> in: aFolder image: anImageFile vm: aVmFile [

	^ self classForThisSystem new
		  setFolder: aFolder image: anImageFile vm: aVmFile;
		  yourself
]

{ #category : 'private' }
TOImageCopy >> associationsForLimit: seconds [
	"Answer the variables that my script begins with."

	^ {
		  ('folder' -> folder fullName).
		  ('image' -> imageFile fullName).
		  ('changes' -> (imageFile withoutExtension fullName , '.changes')).
		  ('origin' -> imageFile parent fullName).
		  ('vm' -> vmFile fullName).
		  ('limit' -> seconds asInteger asString) }
]

{ #category : 'accessing' }
TOImageCopy >> contentsOf: aName [
	"Answer an empty text when the run did not write the file. The state of an image is large: to decode it at once is much faster than letter by letter."

	^ (folder / aName) exists
		  ifTrue: [ (folder / aName binaryReadStreamDo: [ :stream | stream upToEnd ]) utf8Decoded ]
		  ifFalse: [ '' ]
]

{ #category : 'running' }
TOImageCopy >> delete [
	"A folder that was there before me is not mine."

	isStarted ifTrue: [ folder ensureDeleteAll ]
]

{ #category : 'accessing' }
TOImageCopy >> exitCode [

	^ (folder / 'exit') contents trimBoth asInteger
]

{ #category : 'accessing' }
TOImageCopy >> folder [

	^ folder
]

{ #category : 'initialization' }
TOImageCopy >> initialize [

	super initialize.
	isStarted := false
]

{ #category : 'testing' }
TOImageCopy >> isFinished [

	^ (folder / 'exit') exists
]

{ #category : 'testing' }
TOImageCopy >> isTimedOut [

	^ (folder / 'timeout') exists
]

{ #category : 'accessing' }
TOImageCopy >> output [
	"Answer what the image wrote on its console."

	^ (folder / 'output.txt') exists
		  ifTrue: [ folder / 'output.txt' binaryReadStreamDo: [ :stream | stream upToEnd asString ] ]
		  ifFalse: [ '' ]
]

{ #category : 'private' }
TOImageCopy >> pause [

	(Delay forMilliseconds: 20) wait
]

{ #category : 'private' }
TOImageCopy >> quoted: aString [
	"Answer the text as the shell of this system reads it."

	^ self subclassResponsibility
]

{ #category : 'initialization' }
TOImageCopy >> setFolder: aFolder image: anImageFile vm: aVmFile [

	folder := aFolder asAbsolute.
	imageFile := anImageFile asAbsolute.
	vmFile := aVmFile asAbsolute
]

{ #category : 'private' }
TOImageCopy >> shellScript [
	"Answer the source of the script that runs outside of Pharo: it makes the copy, runs it, and stops it at the limit."

	^ self subclassResponsibility
]

{ #category : 'running' }
TOImageCopy >> start: aScript files: associations limit: seconds [
	"Each association has the name of a file and a block that writes it on a stream. The script finds these files in its working directory."

	folder exists ifTrue: [ TOError signal: folder fullName , ' is already there' ].
	isStarted := true.
	folder ensureCreateDirectory.
	#( 'home' 'tmp' ) do: [ :each | (folder / each) ensureCreateDirectory ].
	associations do: [ :each | folder / each key writeStreamDo: each value ].
	folder / 'script.st' writeStreamDo: [ :stream |
			self writeOpeningOn: stream.
			stream << (aScript copyReplaceAll: '!' with: '!!').
			stream
				<< 'Smalltalk snapshot: false andQuit: true.';
				lf ].
	self startShellScriptWithLimit: seconds
]

{ #category : 'running' }
TOImageCopy >> start: aScript limit: seconds [

	self start: aScript files: #(  ) limit: seconds
]

{ #category : 'running' }
TOImageCopy >> startShellScriptWithLimit: seconds [
	"Start the script that copies the image, runs the copy, and stops it at the limit. It writes `pid` when the image runs, `timeout` when the limit is reached, and `exit` at the end."

	self subclassResponsibility
]

{ #category : 'running' }
TOImageCopy >> stop [
	"Stop the process that my shell script started, and wait until the script saw its end."

	self subclassResponsibility
]

{ #category : 'running' }
TOImageCopy >> waitUntilFinished [

	[ self isFinished ] whileFalse: [ self pause ]
]

{ #category : 'private' }
TOImageCopy >> writeOpeningOn: aStream [
	"Write what the copy does before its script. On most systems this is nothing."

	
]

{ #category : 'private' }
TOImageCopy >> writeShellScriptOn: aStream limit: seconds [
	"The variables come first, then the script."

	^ self subclassResponsibility
]
