"
I say what one replay does: run the tests of an order, and nothing more.

	TOPlan order: anOrder

Only a run that explains a failure does something between two tests: it writes the state of the image, or it keeps a part of it and puts it back. `before:do:` adds such an action. TOImageScript>>act:memory: does them.

	plan before: anOrder victim do: { 'snapshot'. 'state.txt'. '0' }

A test has a number in my text, its position in the order, and the log of the replay speaks of the tests by these numbers.
"
Class {
	#name : 'TOPlan',
	#superclass : 'Object',
	#instVars : [
		'order',
		'deprecationsAsErrors',
		'actions',
		'changes'
	],
	#category : 'TestOrder-Replay',
	#package : 'TestOrder',
	#tag : 'Replay'
}

{ #category : 'instance creation' }
TOPlan class >> order: anOrder [

	^ self new
		  order: anOrder;
		  yourself
]

{ #category : 'accessing' }
TOPlan >> before: aTest do: anAction [

	(actions at: aTest ifAbsentPut: [ OrderedCollection new ]) add: anAction
]

{ #category : 'accessing' }
TOPlan >> changesOf: aSuite [

	^ changes ifNil: [ #(  ) ] ifNotNil: [ changes at: aSuite ifAbsent: [ #(  ) ] ]
]

{ #category : 'accessing' }
TOPlan >> deprecationsAsErrors: aBoolean [

	deprecationsAsErrors := aBoolean
]

{ #category : 'initialization' }
TOPlan >> initialize [

	super initialize.
	deprecationsAsErrors := false.
	actions := IdentityDictionary new
]

{ #category : 'accessing' }
TOPlan >> order [

	^ order
]

{ #category : 'accessing' }
TOPlan >> order: anOrder [

	order := anOrder
]

{ #category : 'accessing' }
TOPlan >> run: aSuite under: someChanges [

	changes ifNil: [ changes := IdentityDictionary new ].
	changes at: aSuite put: someChanges
]

{ #category : 'accessing' }
TOPlan >> scriptClass [
	"A plan without changes runs the code that it always ran."

	^ changes ifNil: [ TOImageScript ] ifNotNil: [ TOChangeScript ]
]

{ #category : 'running' }
TOPlan >> start: aCopy limit: seconds [
	"Run me in this copy of the image, which writes its log into `log.txt`."

	aCopy
		start: ((TOScriptWriter on: self scriptClass) sourceSending: #runPlan:log: arguments: #( 'plan.txt' 'log.txt' ))
		files: { ('plan.txt' -> [ :stream | self writeOn: stream ]) }
		limit: seconds
]

{ #category : 'accessing' }
TOPlan >> under: someChanges [
	"Run all my suites under these changes: see TOChange. An empty list changes nothing, but the tests still get a folder of their own for temporary files."

	order suites do: [ :each | self run: each under: someChanges ]
]

{ #category : 'writing' }
TOPlan >> writeOn: aStream [

	| script number |
	script := TOImageScript new.
	deprecationsAsErrors ifTrue: [ script write: #( 'deprecations as errors' ) on: aStream ].
	number := 0.
	order suites do: [ :suite |
			script
				write: {
						'suite'.
						suite name }
				on: aStream.
			(self changesOf: suite) do: [ :change | change lines do: [ :each | script write: { 'change' } , each on: aStream ] ].
			suite tests do: [ :each |
					number := number + 1.
					(actions at: each ifAbsent: [ #(  ) ]) do: [ :action | script write: { 'do' } , action on: aStream ].
					script
						write: {
								'test'.
								number.
								each builderName.
								each className.
								each selector.
								each index.
								each build }
						on: aStream ] ]
]
