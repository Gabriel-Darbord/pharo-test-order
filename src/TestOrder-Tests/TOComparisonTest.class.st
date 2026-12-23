"
I test which objects TOComparison takes as the same.
"
Class {
	#name : 'TOComparisonTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TOComparisonTest >> blockWith: anObject [

	^ [ anObject ]
]

{ #category : 'private' }
TOComparisonTest >> is: anObject sameAs: anotherObject [

	^ TOComparison new is: anObject sameAs: anotherObject
]

{ #category : 'tests' }
TOComparisonTest >> testBlocks [
	"The same place in the code, with the same value or with another one."

	self assert: (self is: (self blockWith: 3 @ 4) sameAs: (self blockWith: 3 @ 4)).
	self deny: (self is: (self blockWith: 3 @ 4) sameAs: (self blockWith: 3 @ 5)).
	self deny: (self is: [ self ] sameAs: [ self ])
]

{ #category : 'tests' }
TOComparisonTest >> testLimit [
	"What was not compared is not known to be the same."

	| comparison |
	comparison := TOComparison new.
	comparison limit: 3.
	self deny: (comparison is: ((1 to: 5) collect: [ :each | each asString ]) sameAs: ((1 to: 5) collect: [ :each | each asString ]))
]

{ #category : 'tests' }
TOComparisonTest >> testObjectsThatAreOnlyEqualToThemselves [

	self assert: (self is: Semaphore new sameAs: Semaphore new).
	self deny: (self is: Semaphore new sameAs: (Semaphore new
				  signal;
				  yourself))
]

{ #category : 'tests' }
TOComparisonTest >> testObjectsThatHoldThemselves [

	| one other |
	one := Array new: 2.
	one at: 1 put: one.
	other := Array new: 2.
	other at: 1 put: other.
	self assert: (self is: one sameAs: other).
	other at: 2 put: 5.
	self deny: (self is: one sameAs: other)
]

{ #category : 'tests' }
TOComparisonTest >> testValues [

	self assert: (self
			 is: {
					 'abc'.
					 #abc.
					 3.
					 (1 / 3).
					 (2 raisedTo: 100).
					 1.0e200.
					 nil }
			 sameAs: {
					 'abc' copy.
					 #abc.
					 3.
					 (1 / 3).
					 (2 raisedTo: 100).
					 1.0e200.
					 nil }).
	self deny: (self is: 'abc' sameAs: #abc).
	self deny: (self is: 'abc' sameAs: 'abd').
	self deny: (self is: 'abc' sameAs: 'abcd').
	self deny: (self is: Object sameAs: String)
]
