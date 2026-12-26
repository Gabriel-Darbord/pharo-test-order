"
I am a copy of an image on macOS and Linux. The program that makes me and guards the time is a script of the shell.

	TOUnixImageCopy new shellScript
"
Class {
	#name : 'TOUnixImageCopy',
	#superclass : 'TOImageCopy',
	#category : 'TestOrder-Replay',
	#package : 'TestOrder',
	#tag : 'Replay'
}

{ #category : 'private' }
TOUnixImageCopy >> quoted: aString [
	"The shell reads what is between two quotes as it is, so only a quote needs care."

	^ '''{1}''' format: { (aString copyReplaceAll: '''' with: '''\''''') }
]

{ #category : 'private' }
TOUnixImageCopy >> shellScript [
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
TOUnixImageCopy >> startShellScriptWithLimit: seconds [

	folder / 'run.sh' writeStreamDo: [ :stream | self writeShellScriptOn: stream limit: seconds ].
	LibC runCommand: ('sh {1} > /dev/null 2>&1 < /dev/null &' format: { (self quoted: (folder / 'run.sh') fullName) })
]

{ #category : 'running' }
TOUnixImageCopy >> stop [

	[ self isFinished or: [ (folder / 'pid') exists and: [ (folder / 'pid') size > 1 ] ] ] whileFalse: [ self pause ].
	[ self isFinished ] whileFalse: [
			LibC runCommand: ('kill -9 {1} 2> /dev/null' format: { (folder / 'pid') contents trimBoth }).
			self pause ]
]

{ #category : 'private' }
TOUnixImageCopy >> writeShellScriptOn: aStream limit: seconds [

	(self associationsForLimit: seconds) do: [ :each |
			(aStream << each key << '=')
				<< (self quoted: each value);
				lf ].
	aStream << self shellScript withUnixLineEndings
]
