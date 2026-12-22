"
I answer the verdict on an order: what its last test, the victim, does when the order is replayed.

	oracle := TOOracle on: aReplayer.
	oracle verdictOf: anOrder.
	oracle firstOf: orders suchThat: [ :verdict | verdict isReproduction ]

I remember my answers, so the search does not run the same order twice. A repeated run is asked with `verdictsOf:times:`, which always runs.

`expected:` is the failure to reproduce. Without it, any failure of the victim is a reproduction.
"
Class {
	#name : 'TOOracle',
	#superclass : 'Object',
	#instVars : [
		'replayer',
		'deprecationsAsErrors',
		'expected',
		'known',
		'count',
		'missing'
	],
	#category : 'TestOrder-Search',
	#package : 'TestOrder',
	#tag : 'Search'
}

{ #category : 'instance creation' }
TOOracle class >> on: aReplayer [

	^ self new
		  replayer: aReplayer;
		  yourself
]

{ #category : 'accessing' }
TOOracle >> count [
	"Answer how many orders were run."

	^ count
]

{ #category : 'accessing' }
TOOracle >> deprecationsAsErrors: aBoolean [

	deprecationsAsErrors := aBoolean
]

{ #category : 'running' }
TOOracle >> doesReproduce: aSnippet [
	"The stack that the image prints names the exception, and the class and the selector of the test."

	| output victim |
	count := count + 1.
	victim := aSnippet victim.
	output := replayer outputOfFailing: aSnippet source.
	^ output isNotNil and: [
			  {
				  expected exceptionName.
				  victim className.
				  ('>>' , victim selector) } allSatisfy: [ :each | output includesSubstring: each ] ]
]

{ #category : 'accessing' }
TOOracle >> expected [

	^ expected
]

{ #category : 'accessing' }
TOOracle >> expected: aResult [
	"What I remember was compared with another failure."

	expected := aResult.
	known removeAll
]

{ #category : 'private' }
TOOracle >> firstKnownIn: verdicts suchThat: aBlock [
	"Answer nil while an earlier order has no verdict, and when no order fits."

	verdicts withIndexDo: [ :each :index |
			each ifNil: [ ^ nil ].
			(aBlock value: each) ifTrue: [ ^ index ] ].
	^ nil
]

{ #category : 'asking' }
TOOracle >> firstOf: orders suchThat: aBlock [
	"Answer the index of the first order whose verdict fits the block, or 0. The orders run at the same time, and I stop as soon as the first one is certain, so the answer does not depend on which image is the fastest."

	| verdicts unknown |
	verdicts := orders collect: [ :each | known at: (self keyOf: each) ifAbsent: [ nil ] ].
	unknown := (1 to: orders size) select: [ :each | (verdicts at: each) isNil ].
	self
		run: (unknown collect: [ :each | orders at: each ])
		do: [ :index :verdict |
				verdicts at: (unknown at: index) put: verdict.
				known at: (self keyOf: (orders at: (unknown at: index))) put: verdict ]
		while: [ (self firstKnownIn: verdicts suchThat: aBlock) isNil ].
	^ (self firstKnownIn: verdicts suchThat: aBlock) ifNil: [ 0 ]
]

{ #category : 'initialization' }
TOOracle >> initialize [

	super initialize.
	known := Dictionary new.
	missing := Set new.
	count := 0.
	deprecationsAsErrors := false
]

{ #category : 'private' }
TOOracle >> keyOf: anOrder [
	"The tests are compared by identity. The limits of the suites count, because resources are reset there."

	^ Array streamContents: [ :stream |
			  anOrder suites do: [ :suite |
					  stream nextPut: nil.
					  stream nextPutAll: suite tests ] ]
]

{ #category : 'running' }
TOOracle >> logsOf: plans [
	"Run plans that do more than an order. I do not remember them."

	count := count + plans size.
	^ replayer logsOf: plans
]

{ #category : 'accessing' }
TOOracle >> missing [
	"Answer the tests that the image had not, and that my runs left out."

	^ missing
]

{ #category : 'running' }
TOOracle >> planOf: anOrder [

	^ (TOPlan order: anOrder)
		  deprecationsAsErrors: deprecationsAsErrors;
		  yourself
]

{ #category : 'accessing' }
TOOracle >> replayer [

	^ replayer
]

{ #category : 'accessing' }
TOOracle >> replayer: aReplayer [

	replayer := aReplayer
]

{ #category : 'running' }
TOOracle >> run: orders do: aBlock while: aCondition [

	replayer
		run: (orders collect: [ :each | self planOf: each ])
		do: [ :index :log |
				count := count + 1.
				missing addAll: log missingTests.
				aBlock value: index value: (log verdictExpecting: expected) ]
		while: aCondition
]

{ #category : 'asking' }
TOOracle >> verdictOf: anOrder [

	^ known at: (self keyOf: anOrder) ifAbsentPut: [ (self verdictsOf: anOrder times: 1) first ]
]

{ #category : 'asking' }
TOOracle >> verdictsOf: anOrder times: anInteger [

	^ self verdictsOfAll: (Array new: anInteger withAll: anOrder)
]

{ #category : 'asking' }
TOOracle >> verdictsOfAll: orders [

	| verdicts |
	verdicts := Array new: orders size.
	self run: orders do: [ :index :verdict | verdicts at: index put: verdict ] while: [ true ].
	^ verdicts
]
