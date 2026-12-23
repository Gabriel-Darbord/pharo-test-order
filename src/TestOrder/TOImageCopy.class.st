"
I am a fresh copy of an image and its changes file, in a folder of its own, that runs one script and ends.

	copy := TOImageCopy in: 'work/copy-1' asFileReference image: 'Pharo.image' asFileReference vm: vmFile.
	copy start: 'Transcript show: 42' limit: 60.
	copy isFinished.
	copy delete

The image that I copy is only read. The home folder and the folder for temporary files of the copy are in its folder too, so that its settings and its files are not the ones of the user, and so that two copies do not meet.

A shell script makes the copy, starts the virtual machine and stops it at the time limit, so the limit holds even when the image that started me is gone. I work on macOS and Linux.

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

{ #category : 'instance creation' }
TOImageCopy class >> in: aFolder image: anImageFile vm: aVmFile [

	^ self new
		  setFolder: aFolder image: anImageFile vm: aVmFile;
		  yourself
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
	"The shell reads what is between two quotes as it is, so only a quote needs care."

	^ '''{1}''' format: { (aString copyReplaceAll: '''' with: '''\''''') }
]

{ #category : 'initialization' }
TOImageCopy >> setFolder: aFolder image: anImageFile vm: aVmFile [

	folder := aFolder asAbsolute.
	imageFile := anImageFile asAbsolute.
	vmFile := aVmFile asAbsolute
]

{ #category : 'private' }
TOImageCopy >> shellScript [
	"cp shares the blocks of the files where the file system can. The part between parentheses is the clock: it only stops the process that this script started, and ends with it."

	^ 'cd "$folder" || exit 1
copy() {
	cp -c "$1" "$2" 2> /dev/null || cp --reflink=auto "$1" "$2" 2> /dev/null || cp "$1" "$2"
}
copy "$image" copy.image
copy "$changes" copy.changes
chmod u+w copy.image copy.changes
for each in "$origin"/*.sources; do [ -e "$each" ] && ln -s "$each" .; done
[ -e "$origin/pharo.version" ] && cp "$origin/pharo.version" .
HOME="$PWD/home" TMPDIR="$PWD/tmp" "$vm" --headless copy.image st --no-source script.st > output.txt 2>&1 < /dev/null &
pid=$!
echo $pid > pid
(
	seconds=0
	while [ $seconds -lt $limit ] && kill -0 $pid 2> /dev/null; do sleep 1; seconds=$((seconds + 1)); done
	if kill -0 $pid 2> /dev/null; then touch timeout; kill -9 $pid; fi
) &
wait $pid
echo $? > exit.tmp
mv exit.tmp exit
'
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
			stream << (aScript copyReplaceAll: '!' with: '!!').
			stream
				<< 'Smalltalk snapshot: false andQuit: true.';
				lf ].
	folder / 'run.sh' writeStreamDo: [ :stream | self writeShellScriptOn: stream limit: seconds ].
	LibC runCommand: ('sh {1} > /dev/null 2>&1 < /dev/null &' format: { (self quoted: (folder / 'run.sh') fullName) })
]

{ #category : 'running' }
TOImageCopy >> start: aScript limit: seconds [

	self start: aScript files: #(  ) limit: seconds
]

{ #category : 'running' }
TOImageCopy >> stop [
	"Stop the process that my shell script started, and wait until the script saw its end."

	[ self isFinished or: [ (folder / 'pid') exists and: [ (folder / 'pid') size > 1 ] ] ] whileFalse: [ self pause ].
	[ self isFinished ] whileFalse: [
			LibC runCommand: ('kill -9 {1} 2> /dev/null' format: { (folder / 'pid') contents trimBoth }).
			self pause ]
]

{ #category : 'running' }
TOImageCopy >> waitUntilFinished [

	[ self isFinished ] whileFalse: [ self pause ]
]

{ #category : 'private' }
TOImageCopy >> writeShellScriptOn: aStream limit: seconds [

	{
		('folder' -> folder fullName).
		('image' -> imageFile fullName).
		('changes' -> (imageFile withoutExtension fullName , '.changes')).
		('origin' -> imageFile parent fullName).
		('vm' -> vmFile fullName).
		('limit' -> seconds asInteger asString) } do: [ :each |
			(aStream << each key << '=')
				<< (self quoted: each value);
				lf ].
	aStream << self shellScript withUnixLineEndings
]
