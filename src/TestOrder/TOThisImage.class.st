"
I list and run tests in this image, with the messages of TOReplayer, which does it in copies. I am there to record a run while you work: what the tests change stays changed, and I do not replay anything.

	(TORecorder on: TOThisImage new) runPackages: #( 'Collections-Tests' )
"
Class {
	#name : 'TOThisImage',
	#superclass : 'Object',
	#category : 'TestOrder-Record',
	#package : 'TestOrder',
	#tag : 'Record'
}

{ #category : 'private' }
TOThisImage >> answersTo: requestLines from: aBlock [

	^ self withFolder: [ :folder |
			  | script |
			  script := TOImageScript new.
			  folder / 'request.txt' writeStreamDo: [ :stream | requestLines do: [ :each | script write: each on: stream ] ].
			  aBlock value: (folder / 'request.txt') fullName value: (folder / 'answers.txt') fullName.
			  script linesIn: folder / 'answers.txt' ]
]

{ #category : 'running' }
TOThisImage >> list: requestLines [

	^ self answersTo: requestLines from: [ :request :answers | TOImageScript new listTests: request to: answers ]
]

{ #category : 'running' }
TOThisImage >> logOf: aPlan [

	^ self withFolder: [ :folder |
			  folder / 'plan.txt' writeStreamDo: [ :stream | aPlan writeOn: stream ].
			  TOImageScript new runPlan: (folder / 'plan.txt') fullName log: (folder / 'log.txt') fullName.
			  TOLog order: aPlan order readFrom: folder / 'log.txt' ]
]

{ #category : 'running' }
TOThisImage >> textsOfFailures: requestLines [

	^ self answersTo: requestLines from: [ :request :answers | TOImageScript new writeTextsOfFailures: request to: answers ]
]

{ #category : 'private' }
TOThisImage >> withFolder: aBlock [

	| folder |
	folder := FileLocator temp asFileReference / ('testorder-' , (UUID new asString first: 8)).
	folder ensureCreateDirectory.
	^ [ aBlock value: folder ] ensure: [ folder ensureDeleteAll ]
]
