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

{ #category : 'private' }
TOComparisonTest >> itemIn: aCollection [
	"The collection holds the item, and the item holds the collection."

	| item |
	item := Array with: aCollection with: Object new.
	aCollection add: item.
	^ item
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
TOComparisonTest >> testObjectOnBothSides [
	"The first element is the same object in both arrays. It holds the second element of the first array, and not the one of the other array."

	| inner outer |
	inner := Object new.
	outer := { inner }.
	self assert: (self
			 is: {
					 outer.
					 inner }
			 sameAs: {
					 outer.
					 inner }).
	self deny: (self
			 is: {
					 outer.
					 inner }
			 sameAs: {
					 outer.
					 Object new }).
	self deny: (self
			 is: {
					 inner.
					 outer }
			 sameAs: {
					 Object new.
					 outer })
]

{ #category : 'tests' }
TOComparisonTest >> testObjectThatIsNotInTheRegistry [
	"The registry is on both sides, and holds only one of the two items."

	| registry one other third |
	registry := OrderedCollection new.
	one := self itemIn: registry.
	third := self itemIn: registry.
	other := Array with: registry with: Object new.
	self deny: (TOComparison new is: one sameAs: other builtAgainAs: third).
	self deny: (TOComparison new is: other sameAs: one builtAgainAs: third)
]

{ #category : 'tests' }
TOComparisonTest >> testObjectsInOneRegistry [
	"A class makes a new item for each suite, and a registry on both sides holds all of them."

	| registry one other third comparison |
	registry := OrderedCollection new.
	one := self itemIn: registry.
	other := self itemIn: registry.
	third := self itemIn: registry.
	comparison := TOComparison new.
	self deny: (comparison is: one sameAs: other).
	self assert: (comparison is: one sameAs: other builtAgainAs: third).
	self deny: (comparison is: third sameAs: other builtAgainAs: one).
	self deny: (comparison is: one sameAs: third builtAgainAs: other)
]

{ #category : 'tests' }
TOComparisonTest >> testObjectsInOneRegistryThatStay [
	"The class gives the same item to each suite. So the other item is another one, although the two are alike."

	| registry one other |
	registry := OrderedCollection new.
	one := self itemIn: registry.
	other := self itemIn: registry.
	self deny: (TOComparison new is: { one } sameAs: { other } builtAgainAs: { one }).
	self assert: (TOComparison new is: { one } sameAs: { one } builtAgainAs: { one })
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
TOComparisonTest >> testPartnersStay [
	"Each comparison knows the partners that the earlier ones found, and a comparison that fails leaves none."

	| comparison one other |
	comparison := TOComparison new.
	one := Object new.
	other := Object new.
	self deny: (comparison
			 is: {
					 one.
					 1 }
			 sameAs: {
					 Object new.
					 2 }).
	self assert: (comparison is: one sameAs: other).
	self assert: (comparison is: { one } sameAs: { other }).
	self deny: (comparison is: { one } sameAs: { Object new }).
	self deny: (comparison is: { Object new } sameAs: { other })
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

{ #category : 'tests' }
TOComparisonTest >> testWhichObjectIsTheSameOne [
	"The elements are alike in both arrays, and only one array holds the same object twice."

	| shared |
	shared := Object new.
	self assert: (self
			 is: {
					 shared.
					 shared }
			 sameAs: (Array new: 2 withAll: Object new)).
	self deny: (self
			 is: {
					 shared.
					 shared }
			 sameAs: {
					 Object new.
					 Object new }).
	self deny: (self
			 is: {
					 Object new.
					 Object new }
			 sameAs: {
					 shared.
					 shared })
]
