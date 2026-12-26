"
I write the methods of a class as one script, so that an image can run them without the class. A replay needs this: the copy it runs in must stay as the user's image is, and loading code there would compile methods, announce changes and fill caches, which can hide the failure that is searched.

Each method becomes a block in a variable, and a message to `self` becomes the evaluation of that block:

	(TOScriptWriter on: TOImageScript) sourceSending: #runPlan:log: arguments: #( 'plan.txt' 'log.txt' )

The class must keep some rules, which `brokenRules` checks: no instance variable, no `super`, `self` only to call its own methods, an answer only as the last statement, and four arguments at most.
"
Class {
	#name : 'TOScriptWriter',
	#superclass : 'Object',
	#instVars : [
		'scriptClass'
	],
	#category : 'TestOrder-Replay',
	#package : 'TestOrder',
	#tag : 'Replay'
}

{ #category : 'instance creation' }
TOScriptWriter class >> on: aClass [

	^ self new
		  scriptClass: aClass;
		  yourself
]

{ #category : 'private' }
TOScriptWriter >> bodyOf: aMethod [
	"Change the source from its end to its start, so that the positions that are left stay right."

	| tree source patches start |
	tree := aMethod ast.
	source := aMethod sourceCode.
	patches := OrderedCollection new.
	(self selfSendsIn: aMethod) do: [ :each |
			patches add: {
					each receiver start.
					each receiver stop.
					(self variableFor: each selector) }.
			each arguments
				ifEmpty: [
						patches add: {
								(each stop - each selector size + 1).
								each stop.
								'value' } ]
				ifNotEmpty: [
						each keywordsPositions with: each selector keywords do: [ :position :keyword |
								patches add: {
										position.
										(position + keyword size - 1).
										'value:' } ] ] ].
	tree statements last isReturn ifTrue: [
			patches add: {
					tree statements last start.
					tree statements last start.
					'' } ].
	(patches sort: [ :a :b | a first >= b first ]) do: [ :each |
		source := source copyReplaceFrom: each first to: each second with: each third ].
	start := tree arguments ifEmpty: [ aMethod selector size ] ifNotEmpty: [ tree arguments last stop ].
	^ source allButFirst: start
]

{ #category : 'checking' }
TOScriptWriter >> brokenRules [
	"Answer a text for each place where a method of the class could not be a block."

	^ Array streamContents: [ :stream |
			  scriptClass instVarNames ifNotEmpty: [ stream nextPut: 'The class has instance variables' ].
			  scriptClass methods do: [ :each |
					  self rulesBrokenBy: each do: [ :text |
							  stream nextPut: (' ' join: {
										   each selector printString.
										   text }) ] ] ]
]

{ #category : 'checking' }
TOScriptWriter >> knows: aSelector [
	"The class or one of its superclasses must have the method. What every object understands does not count, because the script has no object."

	^ (scriptClass lookupSelector: aSelector) isNotNil and: [
		  (scriptClass lookupSelector: aSelector) methodClass inheritsFrom: Object ]
]

{ #category : 'private' }
TOScriptWriter >> methodsReachableFrom: selectors [
	"I compare selectors: a method can be wrapped by a coverage tool, and the wrapper is not equal to itself."

	| found todo |
	found := OrderedCollection new.
	todo := OrderedCollection withAll: selectors.
	[ todo isEmpty ] whileFalse: [
			| selector |
			selector := todo removeFirst.
			(found includes: selector) ifFalse: [
					found add: selector.
					todo addAll: ((self selfSendsIn: (scriptClass lookupSelector: selector)) collect: [ :each | each selector ]) ] ].
	^ found collect: [ :each | scriptClass lookupSelector: each ]
]

{ #category : 'checking' }
TOScriptWriter >> rulesBrokenBy: aMethod do: aBlock [

	| tree sends |
	tree := aMethod ast.
	sends := self selfSendsIn: aMethod.
	aMethod numArgs > 4 ifTrue: [ aBlock value: 'has more than four arguments' ].
	tree allChildren do: [ :each |
			(each isReturn and: [ each ~~ tree statements last ]) ifTrue: [ aBlock value: 'answers before its last statement' ].
			(each isVariable and: [ each isSuperVariable ]) ifTrue: [ aBlock value: 'uses super' ].
			(each isVariable and: [ each isSelfVariable and: [ sends noneSatisfy: [ :send | send receiver == each ] ] ]) ifTrue: [
				aBlock value: 'uses self for something else than a message' ] ].
	sends do: [ :each |
			(self knows: each selector) ifFalse: [ aBlock value: ('sends {1} to self, which the class has not' format: { each selector }) ].
			each parent isCascade ifTrue: [ aBlock value: 'sends a cascade to self' ] ]
]

{ #category : 'accessing' }
TOScriptWriter >> scriptClass: aClass [

	scriptClass := aClass
]

{ #category : 'private' }
TOScriptWriter >> selfSendsIn: aMethod [

	^ aMethod ast allChildren select: [ :each | each isMessage and: [ each receiver isSelfVariable ] ]
]

{ #category : 'writing' }
TOScriptWriter >> sourceSending: aSelector arguments: arguments [

	^ String streamContents: [ :stream |
			  self writeBlocksFor: { aSelector } on: stream.
			  stream << (self variableFor: aSelector).
			  arguments ifEmpty: [ stream << ' value' ] ifNotEmpty: [ arguments do: [ :each | stream << ' value: ' << each printString ] ].
			  stream
				  << '.';
				  lf ]
]

{ #category : 'private' }
TOScriptWriter >> variableFor: aSelector [
	"Such as runPlanLog for runPlan:log:."

	^ String streamContents: [ :stream |
			  (aSelector substrings: ':') withIndexDo: [ :each :index |
					  stream << (index = 1
						   ifTrue: [ each ]
						   ifFalse: [ each capitalized ]) ].
			  stream << 'Block' ]
]

{ #category : 'writing' }
TOScriptWriter >> writeBlocksFor: selectors on: aStream [
	"Write a variable for each method that these ones need, and its block."

	| methods |
	methods := self methodsReachableFrom: selectors.
	aStream << '| '.
	methods do: [ :each |
			aStream
				<< (self variableFor: each selector);
				space ].
	aStream
		<< '|';
		lf.
	methods do: [ :each | self writeMethod: each on: aStream ]
]

{ #category : 'writing' }
TOScriptWriter >> writeMethod: aMethod on: aStream [

	| tree |
	tree := aMethod ast.
	aStream << (self variableFor: aMethod selector) << ' := ['.
	tree arguments ifNotEmpty: [
			tree arguments do: [ :each | aStream << ' :' << each name ].
			aStream << ' |' ].
	aStream << (self bodyOf: aMethod) trimRight.
	aStream
		<< ' ].';
		lf
]
