"
I am the exact order in which tests run: a list of suites, each a list of tests. I am a list and never a seed, because removing a test changes what a seed gives for the others.

I never change. A shorter order is another object, which shares my tests and keeps my suite limits:

	| order |
	order := TOOrder suites: { TOSuite named: 'Collections-Tests' tests: {
		TOTest className: 'SetTest' selector: 'testAdd'.
		TOTest className: 'BagTest' selector: 'testAdd' } }.
	order without: { order tests first }
"
Class {
	#name : 'TOOrder',
	#superclass : 'Object',
	#instVars : [
		'suites'
	],
	#category : 'TestOrder-Orders',
	#package : 'TestOrder',
	#tag : 'Orders'
}

{ #category : 'instance creation' }
TOOrder class >> suites: aCollection [
	"A suite without tests has no effect on a run, so I leave it out."

	^ self new setSuites: (aCollection reject: [ :each | each isEmpty ])
]

{ #category : 'copying' }
TOOrder >> followedBy: anOrder [
	"The two orders keep their own suites, even when the names are the same."

	^ self class suites: suites , anOrder suites
]

{ #category : 'grouping' }
TOOrder >> groupsByClass: aCollection [
	"Answer these of my tests as groups, one for each class in each suite. The tests of a class may be apart in the order."

	^ (self keeping: aCollection) suites flatCollect: [ :suite |
		  suite classNames collect: [ :className | suite tests select: [ :each | each className = className ] ] ]
]

{ #category : 'grouping' }
TOOrder >> groupsBySuite: aCollection [
	"Answer these of my tests as groups, one for each suite."

	^ (self keeping: aCollection) suites collect: [ :each | each tests ]
]

{ #category : 'grouping' }
TOOrder >> groupsByTest: aCollection [
	"Answer these of my tests, each as a group of its own."

	^ aCollection asArray collect: [ :each | { each } ]
]

{ #category : 'comparing' }
TOOrder >> hasSameTestsAs: anOrder [

	^ suites size = anOrder suites size and: [
			  suites with: anOrder suites do: [ :mine :other |
					  mine tests size = other tests size ifFalse: [ ^ false ].
					  mine tests with: other tests do: [ :a :b | (a isSameTestAs: b) ifFalse: [ ^ false ] ] ].
			  true ]
]

{ #category : 'copying' }
TOOrder >> insertingBeforeVictim: aCollection from: anOrder [
	"The tests go into the suite of the victim, because a suite of their own would end the suite that the victim shares with the tests before it, and reset its resources. In anOrder, the tests of another suite share no instance with this one, so they must not do so here."

	| last own added |
	last := suites last.
	own := (anOrder suites detect: [ :each | each tests identityIncludes: self victim ]) tests asIdentitySet.
	added := aCollection collect: [ :each |
			         (own includes: each)
				         ifTrue: [ each ]
				         ifFalse: [ each builtAfter: last tests ] ].
	^ self class suites: suites allButLast , { (last withTests: last tests allButLast , added asArray , { last tests last }) }
]

{ #category : 'copying' }
TOOrder >> keeping: aCollection [
	"Answer my order with these of my tests only. Where a test is counts, not only what it names, so I compare by identity."

	| kept |
	kept := aCollection asIdentitySet.
	^ self class suites: (suites collect: [ :suite | suite select: [ :each | kept includes: each ] ])
]

{ #category : 'printing' }
TOOrder >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self size asString << ' tests in ' << suites size asString << ' suites)'
]

{ #category : 'initialization' }
TOOrder >> setSuites: aCollection [
	"A test tells its place by being the object that it is. So when an object comes a second time, a copy takes that place."

	| seen |
	seen := IdentitySet new.
	suites := aCollection asArray collect: [ :suite |
			          | tests |
			          tests := suite tests collect: [ :each |
					                   (seen includes: each)
						                   ifTrue: [ each copy ]
						                   ifFalse: [ seen add: each ] ].
			          tests = suite tests
				          ifTrue: [ suite ]
				          ifFalse: [ suite withTests: tests ] ]
]

{ #category : 'accessing' }
TOOrder >> size [

	^ suites sumNumbers: [ :each | each tests size ]
]

{ #category : 'accessing' }
TOOrder >> suites [

	^ suites
]

{ #category : 'accessing' }
TOOrder >> tests [

	^ suites flatCollect: [ :each | each tests ]
]

{ #category : 'accessing' }
TOOrder >> testsBeforeVictim [

	^ self tests allButLast
]

{ #category : 'accessing' }
TOOrder >> testsNamed: aString [
	"Parameters can differ only by a #, as the arrays #(#a) and #(a) do. So the tests with exactly this name come first, and only when there is none may a # be missing."

	| tests exact |
	tests := self tests.
	exact := tests select: [ :each | each isExactlyNamed: aString ].
	^ exact ifEmpty: [ tests select: [ :each | each isNamed: aString ] ]
]

{ #category : 'copying' }
TOOrder >> upTo: aTest [
	"Answer my order until this test, which is its last one."

	| found |
	found := false.
	^ self class suites: (suites collect: [ :suite |
				   suite select: [ :each |
						   | wanted |
						   wanted := found not.
						   each == aTest ifTrue: [ found := true ].
						   wanted ] ])
]

{ #category : 'accessing' }
TOOrder >> victim [
	"The test that a replay of me is about: the last one."

	^ suites last tests last
]

{ #category : 'copying' }
TOOrder >> without: aCollection [

	| removed |
	removed := aCollection asIdentitySet.
	^ self class suites: (suites collect: [ :suite | suite reject: [ :each | removed includes: each ] ])
]
