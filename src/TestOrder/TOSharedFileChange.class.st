"
I do what another program does that uses the same name in the folder for temporary files. The value is `write` for a file, `fill` for a file inside a folder, or `remove`.

	TOSharedFileChange value: 'remove' source: 'time' steps: '5' names: #( 'result.zip' )

Only a name that was the same in two runs is of interest: see TOSight>>temporaryNames.
"
Class {
	#name : 'TOSharedFileChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOSharedFileChange class >> candidatesFrom: aSight [
	"For each name that is always the same: what another run left there, and what another run takes away. One step for each place in the code is enough."

	^ aSight temporaryNames flatCollect: [ :temporaryName |
			  | found places |
			  found := aSight stepsOnTemporaryName: temporaryName.
			  places := (found groupedBy: [ :each | each places ]) values collect: [ :each | each first ].
			  places := (places select: [ :each | each number > found first number ]) sorted: [ :a :b | a number < b number ].
			  { (self
				   value: ((found detect: [ :each | each isWriting ]) isMakingFolder
						    ifTrue: [ 'fill' ]
						    ifFalse: [ 'write' ])
				   source: 'time'
				   steps: found first key
				   names: { temporaryName }) } , ((places first: (12 min: places size)) collect: [ :each |
					   self
						   value: 'remove'
						   source: 'time'
						   steps: each key
						   names: { temporaryName } ]) ]
]

{ #category : 'accessing' }
TOSharedFileChange class >> kind [

	^ 'file'
]

{ #category : 'choosing' }
TOSharedFileChange class >> quickCandidatesFrom: aSight [

	^ (self candidatesFrom: aSight) in: [ :all | all first: (4 min: all size) ]
]

{ #category : 'describing' }
TOSharedFileChange >> description [

	| texts |
	texts := {
		         ('remove' -> 'Another program deletes `{1}` in the folder for temporary files, before the step {2}.').
		         ('write' -> 'Another program wrote the file `{1}` in the folder for temporary files, before the step {2}.').
		         ('fill' -> 'Another program has a file in the folder `{1}` for temporary files, before the step {2}.') } asDictionary.
	^ (texts at: value) format: {
			  names first.
			  steps }
]

{ #category : 'describing' }
TOSharedFileChange >> howItHappens [

	^ 'Two images that run their tests at the same time on one computer have the same folder for temporary files. A run that was stopped leaves its files there too.'
]

{ #category : 'describing' }
TOSharedFileChange >> repair [

	^ 'Give each run a name of its own, such as the one that `FileReference newTempFilePrefix:suffix:` answers, or use `FileSystem memory`.'
]

{ #category : 'accessing' }
TOSharedFileChange >> selector [

	^ #meddle:during:
]

{ #category : 'describing' }
TOSharedFileChange >> sideEffects [

	^ 'Nothing else is changed: only this file or folder is touched.'
]

{ #category : 'describing' }
TOSharedFileChange >> title [

	^ 'a file name that another program uses too'
]
