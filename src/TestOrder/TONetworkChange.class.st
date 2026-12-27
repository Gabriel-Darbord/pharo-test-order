"
I let the search for the names of other computers fail, as it does without a network.

	TONetworkChange value: '' source: 'name' steps: 'all'
"
Class {
	#name : 'TONetworkChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TONetworkChange class >> candidatesFrom: aSight [

	^ (aSight sees: 'name')
		  ifTrue: [ { (self value: '' source: 'name' steps: 'all') } ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'accessing' }
TONetworkChange class >> kind [

	^ 'network'
]

{ #category : 'describing' }
TONetworkChange >> description [

	^ 'The names of other computers are not found, as without a network.'
]

{ #category : 'describing' }
TONetworkChange >> howItHappens [

	^ 'The computer has no network, or the server or the name service does not answer.'
]

{ #category : 'testing' }
TONetworkChange >> isAboutSharedThing [

	^ true
]

{ #category : 'describing' }
TONetworkChange >> repair [

	^ 'Let the test start a server of its own, on this computer, or test the code with an answer that is kept in the test.'
]

{ #category : 'accessing' }
TONetworkChange >> selector [

	^ #cutNetwork:during:
]

{ #category : 'describing' }
TONetworkChange >> sideEffects [

	^ 'Only the search for a name fails. An address given as numbers is still reached.'
]

{ #category : 'describing' }
TONetworkChange >> title [

	^ 'the network'
]
