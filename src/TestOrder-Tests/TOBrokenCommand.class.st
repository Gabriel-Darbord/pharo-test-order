"
I am a command that fails while it has something to clean up, such as a copy of an image. I am my own context, to know what was done when the command asks to quit.

	TOBrokenCommand new execute; wasCleanAtExit

On the command line, nothing of the command runs after it asked to quit.
"
Class {
	#name : 'TOBrokenCommand',
	#superclass : 'TOCommand',
	#instVars : [
		'isClean',
		'wasCleanAtExit'
	],
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'accessing' }
TOBrokenCommand >> context [

	^ self
]

{ #category : 'execution' }
TOBrokenCommand >> exitFailure: aString [

	wasCleanAtExit := isClean
]

{ #category : 'initialization' }
TOBrokenCommand >> initialize [

	super initialize.
	isClean := false
]

{ #category : 'execution' }
TOBrokenCommand >> run [

	[ TOError signal: 'This command always fails' ] ensure: [ isClean := true ]
]

{ #category : 'testing' }
TOBrokenCommand >> wasCleanAtExit [

	^ wasCleanAtExit
]
