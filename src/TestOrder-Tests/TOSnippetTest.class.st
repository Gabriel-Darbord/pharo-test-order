"
I test TOSnippet with tests that change nothing, in this image. TOPlantedCasesTest runs snippets that fail, in copies.
"
Class {
	#name : 'TOSnippetTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'tests' }
TOSnippetTest >> testDeprecationsAsErrors [

	| snippet |
	snippet := TOSnippet order: (self orderOf: { ('One' -> #( 'A>>#testOne' )) }).
	self deny: (snippet source includesSubstring: 'Deprecation').
	snippet deprecationsAsErrors: true.
	self assert: (snippet source includesSubstring: 'NeverRewriteDeprecation')
]

{ #category : 'tests' }
TOSnippetTest >> testLastTestIsNotProtected [

	| order |
	order := self orderOf: { ('One' -> #( 'TOPlantedAloneTest>>#testAddsNumbers' 'TOPlantedAloneTest>>#testAlwaysFails' )) }.
	self should: [ Smalltalk compiler evaluate: (TOSnippet order: order) source ] raise: TestFailure
]

{ #category : 'tests' }
TOSnippetTest >> testLastTestThatShouldFail [
	"The class expects this test to fail, so the snippet fails when it passes, and only then."

	| order |
	order := self orderOf: { ('One' -> #( 'TOPlantedExpectedFailureTest>>#testNeedsAMark' )) }.
	self
		assert: (Smalltalk compiler evaluate: ((TOSnippet order: order)
					  expectsPass: true;
					  source))
		equals: 'passed'.
	order := self orderOf: { ('One' -> #( 'TOPlantedAloneTest>>#testAddsNumbers' )) }.
	self
		should: [
				Smalltalk compiler evaluate: ((TOSnippet order: order)
						 expectsPass: true;
						 source) ]
		raise: TestFailure
		whoseDescriptionIncludes: 'Unexpected pass'
		description: 'It passed'
]

{ #category : 'tests' }
TOSnippetTest >> testListThatPasses [
	"A test before the last one may fail."

	| order |
	order := self orderOf: {
			         ('One' -> #( 'TOStateReaderTest>>#testEqualStates' 'TOPlantedAloneTest>>#testAlwaysFails' )).
			         ('Two' -> #( 'TOPlantedAloneTest>>#testAddsNumbers' )) }.
	self assert: (Smalltalk compiler evaluate: (TOSnippet order: order) source) equals: 'passed'
]

{ #category : 'tests' }
TOSnippetTest >> testParametrizedTest [

	| suite source |
	suite := TOSuite named: 'One' tests: { (TOTest
			          builderName: 'TOPlantedParametrizedTest'
			          className: 'TOPlantedParametrizedTest'
			          selector: 'testNumberIsSmall'
			          index: 2
			          label: 'testNumberIsSmall(#number->2)') }.
	source := (TOSnippet order: (TOOrder suites: { suite })) source.
	self assert:
		(source includesSubstring: '#( ''TOPlantedParametrizedTest'' ''TOPlantedParametrizedTest'' ''testNumberIsSmall'' 2 1 )').
	self assert: (Smalltalk compiler evaluate: source) equals: 'passed'
]
