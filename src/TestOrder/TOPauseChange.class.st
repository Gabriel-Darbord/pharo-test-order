"
I stop the whole image for some milliseconds before the test starts to wait or starts a process, as a busy computer does.

	TOPauseChange value: 300 source: 'wait' steps: '1'
"
Class {
	#name : 'TOPauseChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOPauseChange class >> candidatesFrom: aSight [

	^ (aSight firstPlaces: 'wait' limit: 20) flatCollect: [ :each |
		  #( 300 2500 ) collect: [ :time | self value: time source: 'wait' steps: each key ] ]
]

{ #category : 'accessing' }
TOPauseChange class >> kind [

	^ 'pause'
]

{ #category : 'choosing' }
TOPauseChange class >> quickCandidatesFrom: aSight [

	^ (aSight firstPlaces: 'wait' limit: 4) collect: [ :each | self value: 300 source: 'wait' steps: each key ]
]

{ #category : 'describing' }
TOPauseChange >> description [

	^ 'The whole image stands still for {1} milliseconds before the step {2}.' format: {
			  value.
			  steps }
]

{ #category : 'describing' }
TOPauseChange >> howItHappens [

	^ 'The system gives the time of the processor to other programs, the computer sleeps, or a long run of the garbage collector stops the image.'
]

{ #category : 'describing' }
TOPauseChange >> repair [

	^ 'Wait for what must happen, with a semaphore that the other process signals, and not for a time. A limit that is only there to end a broken test can be long.'
]

{ #category : 'accessing' }
TOPauseChange >> selector [

	^ #pause:during:
]

{ #category : 'describing' }
TOPauseChange >> sideEffects [

	^ 'All time limits that run at this moment come to their end, those of SUnit too.'
]

{ #category : 'describing' }
TOPauseChange >> title [

	^ 'the speed of the computer'
]
