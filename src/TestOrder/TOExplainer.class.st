"
I explain a list of tests that makes its last test fail: what did a culprit leave changed in the image, and which change makes the victim fail?

	((TOExplainer on: anOracle) order: anOrder) explain: anOrder tests first

I replay the list with the culprit and without it, and write the state of the image right before the victim in both. The state is only written there, never before the culprit, because reading the image can hide the failure: a time stamp that is read early is remembered.

Then I check the changes by undoing them. A replay keeps a part of the image right before the culprit, such as the object of a compiled method, and puts it back right before the victim. When the victim passes, this part decides. I start with all the changes, and leave out changes as long as the victim passes.
"
Class {
	#name : 'TOExplainer',
	#superclass : 'Object',
	#instVars : [
		'oracle',
		'order',
		'repeats',
		'logBlock'
	],
	#category : 'TestOrder-Explain',
	#package : 'TestOrder',
	#tag : 'Explain'
}

{ #category : 'instance creation' }
TOExplainer class >> on: anOracle [

	^ self new
		  oracle: anOracle;
		  yourself
]

{ #category : 'private' }
TOExplainer >> addDetailsTo: differences without: anOrder [
	"The state has no time stamp for a method that the image had from the start, because they are too many to read. Read them now, for the methods that differ, in two more replays."

	| methods details |
	methods := differences select: [ :each | each isMethod ].
	methods ifEmpty: [ ^ self ].
	details := (oracle logsOf: ({
			             anOrder.
			             order } collect: [ :each |
				             (oracle planOf: each)
					             before: each victim do: { 'details'. 'state.txt' } , (methods collect: [ :method | method name ]);
					             yourself ])) collect: [ :each | self methodsIn: each state ].
	methods do: [ :each |
			each before: (details first at: each name ifAbsent: [ nil ]).
			each after: (details second at: each name ifAbsent: [ nil ]) ]
]

{ #category : 'private' }
TOExplainer >> decidingAmong: differences of: aCulprit [
	"Answer an empty collection when the victim fails even when all the differences are undone. The reducer keeps the first ones that decide, so the most precise ones come first."

	differences ifEmpty: [ ^ #(  ) ].
	(self firstOf: { differences } of: aCulprit) = 0 ifTrue: [ ^ #(  ) ].
	^ (TOReducer firstOf: [ :candidates | self firstOf: candidates of: aCulprit ]) reduce:
		  (differences sorted: [ :each | each precision ] ascending)
]

{ #category : 'private' }
TOExplainer >> differencesBy: aCulprit [

	| without base logs differences |
	base := oracle replayer changesSize asString.
	without := order without: { aCulprit }.
	logs := oracle logsOf: ({
			         without.
			         order.
			         without } collect: [ :each |
				         (oracle planOf: each)
					         before: each victim do: {
							         'snapshot'.
							         'state.txt'.
							         base };
					         yourself ]).
	logs do: [ :each |
			(each state endsWith: 'done' , String lf) ifFalse: [
				TOError signal: 'The state of the image could not be written: ' , (each verdictExpecting: nil) printString ] ].
	differences := (TOStateReader from: logs first state to: logs second state ignoring: logs third state) differences.
	self addDetailsTo: differences without: without.
	^ differences
]

{ #category : 'explaining' }
TOExplainer >> explain: aCulprit [

	| differences deciding undone |
	logBlock value: 'Comparing the image with and without ' , aCulprit name.
	differences := self differencesBy: aCulprit.
	logBlock value: ('	{1} differences' format: { differences size }).
	deciding := self decidingAmong: (differences select: [ :each | each isUndoable ]) of: aCulprit.
	undone := deciding ifNotEmpty: [ self verdictsUndoing: deciding of: aCulprit times: repeats ] ifEmpty: [ nil ].
	(undone isNotNil and: [ undone isAlwaysPass not ]) ifTrue: [ deciding := #(  ) ].
	deciding do: [ :each | logBlock value: '	decides: ' , each description ].
	^ TOExplanation
		  culprit: aCulprit
		  differences: differences
		  deciding: deciding
		  undone: undone
]

{ #category : 'private' }
TOExplainer >> firstOf: candidates of: aCulprit [
	"Answer the index of the first collection of differences without which the victim passes, or 0."

	| verdicts |
	verdicts := (oracle logsOf: (candidates collect: [ :each | self planUndoing: each of: aCulprit ])) collect: [ :each |
		            each verdictExpecting: oracle expected ].
	^ verdicts findFirst: [ :each | each isPass ]
]

{ #category : 'initialization' }
TOExplainer >> initialize [

	super initialize.
	repeats := 1.
	logBlock := [ :text |  ]
]

{ #category : 'accessing' }
TOExplainer >> logTo: aBlock [

	logBlock := aBlock
]

{ #category : 'private' }
TOExplainer >> methodsIn: aText [

	| methods |
	methods := Dictionary new.
	aText lines do: [ :line |
			| fields |
			fields := (line splitOn: Character tab) collect: [ :each | TOImageScript new decode: each ].
			fields first = 'method' ifTrue: [ methods at: fields second put: (fields allButFirst: 2) ] ].
	^ methods
]

{ #category : 'accessing' }
TOExplainer >> oracle: anOracle [

	oracle := anOracle
]

{ #category : 'accessing' }
TOExplainer >> order: anOrder [

	order := anOrder
]

{ #category : 'private' }
TOExplainer >> planUndoing: differences of: aCulprit [

	| plan |
	plan := oracle planOf: order.
	differences do: [ :each |
			plan before: aCulprit do: {
					'keep'.
					each kind.
					each name } ].
	plan before: order victim do: #( 'restore' ).
	^ plan
]

{ #category : 'accessing' }
TOExplainer >> repeats: anInteger [

	repeats := anInteger
]

{ #category : 'private' }
TOExplainer >> verdictsUndoing: differences of: aCulprit times: anInteger [

	| logs |
	logs := oracle logsOf: ((1 to: anInteger) collect: [ :each | self planUndoing: differences of: aCulprit ]).
	^ TOTally of: order verdicts: (logs collect: [ :each | each verdictExpecting: oracle expected ])
]
