"
I test what TOCauseReport says for each end of a search.
"
Class {
	#name : 'TOCauseReportTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'asserting' }
TOCauseReportTest >> assert: aString hasLine: aLine [

	self assertCollection: aString lines includesAll: { aLine }
]

{ #category : 'private' }
TOCauseReportTest >> reportWhere: aBlock [
	"The test looks at the clock two times. The rule gets the changes."

	| search |
	search := TOCauseSearch test: (TOTest named: 'A>>#testVictim') replayer: (TOModelReplayer
			           steps:
			           #( #( 'time' '1' 'microsecondClockValue' 'A>>#one 1 1' ) #( 'time' '2' 'microsecondClockValue'
			                 'A>>#two 1 1' ) )
			           rule: [ :name :changes | aBlock value: changes ]).
	search
		repeats: 2;
		search.
	^ (TOCauseReport on: search) contents
]

{ #category : 'tests' }
TOCauseReportTest >> testBroken [

	| text |
	text := self reportWhere: [ :changes | #broke ].
	self assert: text lines first equals: '# `A>>#testVictim` was not reached'.
	self deny: (text includesSubstring: '## What was tried')
]

{ #category : 'tests' }
TOCauseReportTest >> testFound [

	| text |
	text := self reportWhere: [ :changes |
			        (changes anySatisfy: [ :each | each kind = 'second' and: [ each isControl not and: [ each steps = '2' ] ] ])
				        ifTrue: [ #failed ]
				        ifFalse: [ #passed ] ].
	self assert: text lines first equals: '# `A>>#testVictim` depends on the end of a second between two steps'.
	self assert: text lines third equals: TOCauseReport thirdLine.
	{ '- Without a change, the test passed 2 of 2 times'. '## The end of a second between two steps'.
	'- Failure: TestFailure, `the text`'. '- Assertion: `the assertion`'. '- The test waits before its step 2 until the clock has just passed to the next second. The test failed in the same way 2 of 2 times'.
	'- To compare: The test waits before its step 2, but no second ends there. The test passed 2 of 2 times'.
	'- 1 of the 2 changes of this kind that were tried gave this result'.
	'- `text of A>>#two 1 1`'. '```smalltalk' } do: [ :each | self assert: text hasLine: each ].
	self deny: (text includesSubstring: '## How to go on')
]

{ #category : 'tests' }
TOCauseReportTest >> testNotFound [
	"The report shows what was tried, what the test does not use, and the command that goes on."

	| text |
	text := self reportWhere: [ :changes | #passed ].
	self assert: text lines first equals: '# `A>>#testVictim` depends on nothing that was tried'.
	self assert: text hasLine: '- The end of a second between two steps: 2 changes, and the test ended as it does without them'.
	self assert: (text includesSubstring: 'The test does not use these, so they were not changed: ').
	self assert: (text includesSubstring: TOPortChange basicNew title).
	self assert: text hasLine: '(A selector: #testVictim) runCaseInterleaved.'
]

{ #category : 'tests' }
TOCauseReportTest >> testReportReplacesOnlyItsKind [
	"See TOOutputFile."

	| file |
	file := FileSystem memory / 'report.md'.
	file writeStreamDo: [ :stream | stream << (self reportWhere: [ :changes | #passed ]) ].
	self assert: (TOCauseReport outputAt: file) isReplaceable.
	self deny: (TOCauseSnippet outputAt: file) isReplaceable
]

{ #category : 'tests' }
TOCauseReportTest >> testUnstableTest [
	"Each second run fails, with any change or without."

	| count text |
	count := 0.
	text := self reportWhere: [ :changes |
			        (count := count + 1) odd
				        ifTrue: [ #failed ]
				        ifFalse: [ #passed ] ].
	self assert: text lines first equals: '# `A>>#testVictim` depends on nothing that was tried'.
	self assert: (text includesSubstring: 'The test does not always give the same result, but none of the things below decides.')
]
