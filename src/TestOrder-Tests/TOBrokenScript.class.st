"
I break each rule that TOScriptWriter checks, one in each method. Nothing sends my messages.

	(TOScriptWriter on: TOBrokenScript) brokenRules
"
Class {
	#name : 'TOBrokenScript',
	#superclass : 'Object',
	#instVars : [
		'value'
	],
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'rules' }
TOBrokenScript >> answersEarly: anObject [

	anObject ifNil: [ ^ 1 ].
	^ 2
]

{ #category : 'rules' }
TOBrokenScript >> givesItself [

	^ OrderedCollection with: self
]

{ #category : 'rules' }
TOBrokenScript >> keepsTheRules [

	^ self answersEarly: 3
]

{ #category : 'rules' }
TOBrokenScript >> sendsACascade [

	self
		keepsTheRules;
		givesItself
]

{ #category : 'rules' }
TOBrokenScript >> sendsToSuper [

	^ super hash
]

{ #category : 'rules' }
TOBrokenScript >> sendsWhatIsNotHere [

	^ self hash
]

{ #category : 'rules' }
TOBrokenScript >> takes: a five: b arguments: c or: d more: e [

	^ {
		  a.
		  b.
		  c.
		  d.
		  e }
]
