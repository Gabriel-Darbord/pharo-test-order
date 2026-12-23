"
I am a snippet with an exclamation mark in a comment. The compiler takes my code, and the command `st` of Pharo does not, because the mark ends a piece of code there. A replay of me must say so.
"
Class {
	#name : 'TOBrokenSnippet',
	#superclass : 'TOSnippet',
	#category : 'TestOrder-Tests-Images',
	#package : 'TestOrder-Tests',
	#tag : 'Images'
}

{ #category : 'writing' }
TOBrokenSnippet >> comment [

	^ '"Look out! This mark is in a comment."'
]
