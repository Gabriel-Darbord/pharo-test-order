"
I let another program listen to the port that the test uses.

	TOPortChange value: 42324 source: 'port' steps: 'all'
"
Class {
	#name : 'TOPortChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOPortChange class >> candidatesFrom: aSight [
	"The system chooses the port itself when a program asks for 0."

	^ ((aSight detailsOf: 'port') copyWithout: '0') collect: [ :each | self value: each source: 'port' steps: 'all' ]
]

{ #category : 'accessing' }
TOPortChange class >> kind [

	^ 'port'
]

{ #category : 'reducing' }
TOPortChange >> actsOn: aStep [

	^ aStep detail = value
]

{ #category : 'describing' }
TOPortChange >> description [

	^ 'Another program listens to the port {1}.' format: { value }
]

{ #category : 'describing' }
TOPortChange >> howItHappens [

	^ 'Two images that run their tests at the same time on one computer cannot both listen to one port. After a run, the system can also keep the port for some time.'
]

{ #category : 'testing' }
TOPortChange >> isAboutSharedThing [

	^ true
]

{ #category : 'reducing' }
TOPortChange >> keysIn: aSight [

	^ #(  )
]

{ #category : 'testing' }
TOPortChange >> needsOneImage [

	^ true
]

{ #category : 'describing' }
TOPortChange >> repair [

	^ 'Let the system choose a free port: listen to the port 0 and ask the socket for its local port.'
]

{ #category : 'accessing' }
TOPortChange >> selector [

	^ #takePort:during:
]

{ #category : 'describing' }
TOPortChange >> sideEffects [

	^ 'Nothing else is changed. A test that only connects to this port finds a program that never answers.'
]

{ #category : 'describing' }
TOPortChange >> title [

	^ 'a port that another program uses too'
]
