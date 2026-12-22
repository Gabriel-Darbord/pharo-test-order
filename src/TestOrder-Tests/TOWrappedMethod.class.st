"
I stand in for a method in the dictionary of its class, as the wrappers of a coverage tool do. I answer for the method, also when I am compared, so I am not equal to myself.

	TOWrappedMethod in: TOImageScript during: [ (TOScriptWriter on: TOImageScript) brokenRules ]

The class must not run its methods during the block: I only answer what a reader of the method asks.
"
Class {
	#name : 'TOWrappedMethod',
	#superclass : 'Object',
	#instVars : [
		'method'
	],
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'evaluating' }
TOWrappedMethod class >> in: aClass during: aBlock [
	"Put back what the dictionary had, which can be the wrappers of a coverage tool."

	| methods |
	methods := aClass methodDict copy.
	^ [
		  methods keysAndValuesDo: [ :selector :method | aClass methodDict at: selector put: (self on: method) ].
		  aBlock value ] ensure: [ methods keysAndValuesDo: [ :selector :method | aClass methodDict at: selector put: method ] ]
]

{ #category : 'instance creation' }
TOWrappedMethod class >> on: aMethod [

	^ self new
		  method: aMethod;
		  yourself
]

{ #category : 'comparing' }
TOWrappedMethod >> = anObject [

	^ method = anObject
]

{ #category : 'reflective operations' }
TOWrappedMethod >> doesNotUnderstand: aMessage [

	^ aMessage sendTo: method
]

{ #category : 'comparing' }
TOWrappedMethod >> hash [

	^ method hash
]

{ #category : 'accessing' }
TOWrappedMethod >> method: aMethod [

	method := aMethod
]
