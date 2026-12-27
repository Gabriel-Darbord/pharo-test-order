"
I test TOOrder, with TOSuite and TOTest.
"
Class {
	#name : 'TOOrderTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TOOrderTest >> order [

	^ self orderOf: {
			  ('First' -> #( 'A>>#testOne' 'B>>#testOne' 'A>>#testTwo' )).
			  ('Second' -> #( 'A>>#testOne' 'C>>#testVictim' )) }
]

{ #category : 'tests' }
TOOrderTest >> testEmptySuitesAreLeftOut [

	| order shorter |
	order := self order.
	shorter := order without: order suites first tests.
	self assert: (shorter suites collect: [ :each | each name ]) equals: #( 'Second' )
]

{ #category : 'tests' }
TOOrderTest >> testFollowedByKeepsTheSuiteLimits [

	self assert: (self order followedBy: self order) suites size equals: 4
]

{ #category : 'tests' }
TOOrderTest >> testGroups [

	| order |
	order := self order.
	self assert: ((order groupsBySuite: order testsBeforeVictim) collect: [ :each | each size ] as: Array) equals: #( 3 1 ).
	self assert: ((order groupsByClass: order testsBeforeVictim) collect: [ :each | self namesOf: each ] as: Array) equals: {
			#( 'A>>#testOne' 'A>>#testTwo' ).
			#( 'B>>#testOne' ).
			#( 'A>>#testOne' ) }.
	self assert: (order groupsByTest: order testsBeforeVictim) size equals: 4
]

{ #category : 'tests' }
TOOrderTest >> testInsertingBeforeVictimKeepsTheInstancesApart [
	"The first test is in both suites, so two instances of it ran. In one suite, they must not become one."

	| order added |
	order := self order.
	added := order insertingBeforeVictim: order suites first tests from: order.
	self assert: (added suites second tests collect: [ :each | each name -> each build ] as: Array) equals: {
			('A>>#testOne' -> 1).
			('A>>#testOne (instance 2)' -> 2).
			('B>>#testOne' -> 1).
			('A>>#testTwo (instance 2)' -> 2).
			('C>>#testVictim' -> 1) }
]

{ #category : 'tests' }
TOOrderTest >> testInsertingBeforeVictimPutsATestBack [
	"The two tests before the victim shared their instances with it already."

	| order |
	order := self orderOf: { ('One' -> #( 'A>>#testOne' 'A>>#testTwo' 'A>>#testVictim' )) }.
	self assert:
		(((order without: { order tests second }) insertingBeforeVictim: { order tests second } from: order) hasSameTestsAs: order)
]

{ #category : 'tests' }
TOOrderTest >> testInsertingBeforeVictimStaysInItsSuite [

	| order added |
	order := self order.
	added := order insertingBeforeVictim: { order tests second } from: order.
	self assert: added suites size equals: 2.
	self assert: (self namesOf: added suites second tests) equals: #( 'A>>#testOne' 'B>>#testOne' 'C>>#testVictim' )
]

{ #category : 'tests' }
TOOrderTest >> testNameOfAParametrizedTest [

	| test |
	test := TOTest
		        builderName: 'P'
		        className: 'P'
		        selector: 'testIt'
		        index: 2
		        label: 'testIt(#number->2)'.
	self assert: test name equals: 'P>>#testIt(#number->2)'.
	self assert: (test isNamed: 'P>>testIt').
	self deny: (test isNamed: 'P>>#testIt(#number->1)')
]

{ #category : 'tests' }
TOOrderTest >> testNamesOfTests [

	| test |
	test := TOTest named: ' SetTest>>testAdd '.
	self assert: test className equals: 'SetTest'.
	self assert: test selector equals: 'testAdd'.
	self assert: test name equals: 'SetTest>>#testAdd'.
	#( '' 'testAdd' 'Tests>>SetTest>>testAdd' ) do: [ :each | self should: [ TOTest named: each ] raise: TOError ]
]

{ #category : 'tests' }
TOOrderTest >> testOneTestInTwoPlaces [
	"A place is known by its object, so each place has its own."

	| suite test order |
	test := TOTest named: 'A>>#testOne'.
	suite := (TOSuite named: 'First' tests: {
				          test.
				          (TOTest named: 'B>>#testOne').
				          test })
		         seed: 5;
		         yourself.
	order := TOOrder suites: {
			         suite.
			         suite }.
	self assert: order tests asIdentitySet size equals: 6.
	self assert: order tests first identicalTo: test.
	self
		assert: (self namesOf: (order without: { test }) tests)
		equals: #( 'B>>#testOne' 'A>>#testOne' 'A>>#testOne' 'B>>#testOne' 'A>>#testOne' ).
	self assert: order suites second seed equals: 5
]

{ #category : 'tests' }
TOOrderTest >> testParametersWithTheSignsOfAName [
	"A block prints with >>, and symbols print with a #."

	| name |
	name := 'P>>#testIt(#block->[ ] in P class>>#testParameters)'.
	self assert: (TOTest named: name) className equals: 'P'.
	self assert: (TOTest named: name) name equals: name.
	self assert: (TOTest named: (name copyReplaceAll: 'P>>#testIt' with: 'P>>testIt')) name equals: name
]

{ #category : 'tests' }
TOOrderTest >> testSeedStaysWithTheSuite [

	| suite |
	suite := (TOSuite named: 'S' tests: { (TOTest named: 'A>>#testOne') })
		         seed: 7;
		         yourself.
	self assert: (suite select: [ :each | true ]) seed equals: 7
]

{ #category : 'tests' }
TOOrderTest >> testTestsAreComparedByPlace [
	"A>>#testOne is there twice. Leaving out the first one keeps the second one."

	| order |
	order := self order.
	self
		assert: (self namesOf: (order without: { order tests first }) tests)
		equals: #( 'B>>#testOne' 'A>>#testTwo' 'A>>#testOne' 'C>>#testVictim' ).
	self assert: (self namesOf: (order keeping: { order tests fourth }) tests) equals: #( 'A>>#testOne' )
]

{ #category : 'tests' }
TOOrderTest >> testTestsNamed [
	"The first two names differ only by a #."

	| order |
	order := TOOrder suites:
		         { (TOSuite named: 'S' tests: (#( 'testIt(#a->#(b))' 'testIt(#a->#(#b))' ) withIndexCollect: [ :each :index |
					           TOTest
						           builderName: 'P'
						           className: 'P'
						           selector: 'testIt'
						           index: index
						           label: each ])) }.
	#( 'P>>#testIt(#a->#(#b))' 'P>>testIt(#a->#(#b))' ) do: [ :each |
		self assert: (self namesOf: (order testsNamed: each)) equals: #( 'P>>#testIt(#a->#(#b))' ) ].
	self assert: (self namesOf: (order testsNamed: 'P>>#testIt(#a->#(b))')) equals: #( 'P>>#testIt(#a->#(b))' ).
	#( 'P>>testIt(a->(b))' 'P>>testIt' ) do: [ :each | self assert: (order testsNamed: each) size equals: 2 ].
	self assertEmpty: (order testsNamed: 'P>>testIt(a->(c))')
]

{ #category : 'tests' }
TOOrderTest >> testUpTo [

	| order |
	order := self order.
	self assert: (self namesOf: (order upTo: order tests second) tests) equals: #( 'A>>#testOne' 'B>>#testOne' )
]

{ #category : 'tests' }
TOOrderTest >> testVictimIsTheLastTest [

	self assert: self order victim name equals: 'C>>#testVictim'.
	self assert: (self namesOf: self order testsBeforeVictim) equals: #( 'A>>#testOne' 'B>>#testOne' 'A>>#testTwo' 'A>>#testOne' )
]
