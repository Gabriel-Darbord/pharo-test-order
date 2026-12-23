"
I run plans, each in a fresh copy of an image, several at once.

	replayer := TOReplayer image: 'Pharo.image' asFileReference.
	replayer workers: 4; limit: 600.
	log := replayer logOf: (TOPlan order: anOrder).
	log resultOf: anOrder victim

My copies are made in `folder`, a new folder in the one for temporary files, or in another one that `parent:` names. I delete each copy when its run has ended. `limit` is the time in seconds that one run may take. `workers` is how many images run at once. `vm:` is the virtual machine, by default the one that runs me: it must fit the version of the image.
"
Class {
	#name : 'TOReplayer',
	#superclass : 'Object',
	#instVars : [
		'imageFile',
		'vmFile',
		'folder',
		'workers',
		'limit',
		'keepsCopies',
		'count',
		'parent'
	],
	#category : 'TestOrder-Replay',
	#package : 'TestOrder',
	#tag : 'Replay'
}

{ #category : 'instance creation' }
TOReplayer class >> image: aFileReference [

	^ self new
		  image: aFileReference;
		  yourself
]

{ #category : 'accessing' }
TOReplayer >> changesSize [

	^ (imageFile withoutExtension , 'changes') size
]

{ #category : 'accessing' }
TOReplayer >> count [
	"Answer how many copies I started."

	^ count
]

{ #category : 'private' }
TOReplayer >> deleteEmptyFolder [

	(self folder exists and: [ self folder children isEmpty ]) ifTrue: [ self folder delete ]
]

{ #category : 'private' }
TOReplayer >> discard: aCopy [

	keepsCopies ifFalse: [ aCopy delete ]
]

{ #category : 'accessing' }
TOReplayer >> folder [
	"The copies are in a folder that is mine, so a copy never meets a file of the user, and I may delete the folder."

	^ folder ifNil: [ folder := parent / ('testorder-' , (UUID new asString first: 8)) ]
]

{ #category : 'accessing' }
TOReplayer >> image: aFileReference [
	"An image cannot be replayed without its changes file."

	{
		aFileReference.
		(aFileReference withoutExtension , 'changes') } do: [ :each |
		each exists ifFalse: [ TOError signal: 'There is no file ' , each fullName ] ].
	imageFile := aFileReference
]

{ #category : 'accessing' }
TOReplayer >> imageFile [

	^ imageFile
]

{ #category : 'initialization' }
TOReplayer >> initialize [

	super initialize.
	vmFile := Smalltalk vm fullPath asFileReference.
	parent := FileLocator temp asFileReference.
	workers := 1.
	limit := 600.
	keepsCopies := false.
	count := 0
]

{ #category : 'accessing' }
TOReplayer >> keepsCopies: aBoolean [
	"True leaves the folders of the copies on the disk, to look at what a run left."

	keepsCopies := aBoolean
]

{ #category : 'accessing' }
TOReplayer >> limit [

	^ limit
]

{ #category : 'accessing' }
TOReplayer >> limit: seconds [

	limit := seconds
]

{ #category : 'running' }
TOReplayer >> list: requestLines [
	"Answer the lines that TOImageScript>>listTests:to: writes. It runs in a copy of its own, because it builds all the tests of a package to find their names."

	| copy script |
	script := TOImageScript new.
	copy := self newCopy.
	^ [
		  copy
			  start: ((TOScriptWriter on: TOImageScript) sourceSending: #listTests:to: arguments: #( 'request.txt' 'list.txt' ))
			  files: { ('request.txt' -> [ :stream | requestLines do: [ :each | script write: each on: stream ] ]) }
			  limit: limit.
		  copy waitUntilFinished.
		  (copy folder / 'list.txt') exists ifFalse: [
				  TOError signal: ('The image {1} did not list its tests. It wrote: {2}' format: {
							   imageFile fullName.
							   copy output }) ].
		  script linesIn: copy folder / 'list.txt' ] ensure: [
			  self discard: copy.
			  self deleteEmptyFolder ]
]

{ #category : 'running' }
TOReplayer >> logOf: aPlan [

	self run: { aPlan } do: [ :index :log | ^ log ] while: [ true ]
]

{ #category : 'private' }
TOReplayer >> logOf: aPlan in: aCopy [

	^ [ self readLogOf: aPlan order in: aCopy ] ensure: [ self discard: aCopy ]
]

{ #category : 'running' }
TOReplayer >> logOfSnippet: aSnippet [
	"Run the code of the snippet in a copy, as it is. The log tells about its last test only."

	| copy victim |
	copy := self newCopy.
	victim := {
		          aSnippet order size.
		          aSnippet victim className.
		          aSnippet victim selector asString }.
	^ [
		  copy
			  start: ((TOScriptWriter on: TOImageScript) sourceSending: #runSnippet:victim:log: arguments: {
						   'snippet.st'.
						   victim.
						   'log.txt' })
			  files: { ('snippet.st' -> [ :stream | stream << aSnippet source ]) }
			  limit: limit.
		  copy waitUntilFinished.
		  self readLogOf: aSnippet order in: copy ] ensure: [
			  self discard: copy.
			  self deleteEmptyFolder ]
]

{ #category : 'running' }
TOReplayer >> logsOf: plans [

	| logs |
	logs := Array new: plans size.
	self run: plans do: [ :index :log | logs at: index put: log ] while: [ true ].
	^ logs
]

{ #category : 'private' }
TOReplayer >> newCopy [

	count := count + 1.
	^ TOImageCopy in: self folder / ('copy-' , count asString) image: imageFile vm: vmFile
]

{ #category : 'accessing' }
TOReplayer >> parent: aFileReference [
	"Tell in which folder I make mine."

	parent := aFileReference.
	folder := nil
]

{ #category : 'private' }
TOReplayer >> readLogOf: anOrder in: aCopy [

	^ (TOLog order: anOrder readFrom: aCopy folder / 'log.txt')
		  noteEndOf: aCopy;
		  yourself
]

{ #category : 'running' }
TOReplayer >> run: plans do: aBlock while: aCondition [
	"Start the plans in their order, as many at once as there are workers. Give the log of each to the block as it ends, and stop them all when the condition does not hold any more."

	| next running |
	next := 1.
	running := OrderedCollection new.
	[
		[ aCondition value and: [ next <= plans size or: [ running isNotEmpty ] ] ] whileTrue: [
				[ running size < workers and: [ next <= plans size ] ] whileTrue: [
						running add: next -> (self start: (plans at: next)).
						next := next + 1 ].
				running copy select: [ :each | each value isFinished ] thenDo: [ :each |
						running remove: each.
						aBlock value: each key value: (self logOf: (plans at: each key) in: each value) ].
				(Delay forMilliseconds: 20) wait ] ] ensure: [
			running do: [ :each |
					each value stop.
					self discard: each value ].
			self deleteEmptyFolder ]
]

{ #category : 'private' }
TOReplayer >> start: aPlan [

	| copy |
	copy := self newCopy.
	[
		copy
			start: ((TOScriptWriter on: TOImageScript) sourceSending: #runPlan:log: arguments: #( 'plan.txt' 'log.txt' ))
			files: { ('plan.txt' -> [ :stream | aPlan writeOn: stream ]) }
			limit: limit ] ifCurtailed: [ self discard: copy ].
	^ copy
]

{ #category : 'accessing' }
TOReplayer >> vm: aFileReference [

	aFileReference exists ifFalse: [ TOError signal: 'There is no file ' , aFileReference fullName ].
	vmFile := aFileReference
]

{ #category : 'accessing' }
TOReplayer >> workers [

	^ workers
]

{ #category : 'accessing' }
TOReplayer >> workers: anInteger [

	anInteger < 1 ifTrue: [ TOError signal: 'At least one image must run' ].
	workers := anInteger
]
