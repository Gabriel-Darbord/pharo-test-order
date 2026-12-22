"
I test what TOReport says for each end of an investigation.
"
Class {
	#name : 'TOReportTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'asserting' }
TOReportTest >> assert: aString hasLine: aLine [

	self assertCollection: aString lines includesAll: { aLine }
]

{ #category : 'private' }
TOReportTest >> reportWhere: aBlock [

	| order investigation |
	order := self orderOf: { ('One' -> #( 'A>>#test1' 'A>>#test2' 'B>>#test3' 'B>>#testVictim' )) }.
	investigation := TOInvestigation run: (TORun order: order) victim: 'B>>#testVictim' oracle: (TOModelOracle rule: aBlock).
	investigation
		repeats: 2;
		explains: false;
		investigate.
	^ (TOReport on: investigation) contents
]

{ #category : 'tests' }
TOReportTest >> testBroken [

	self assert: (self reportWhere: [ :names | #broke ]) hasLine: 'The runs did not come to the end of the victim: the model broke'
]

{ #category : 'tests' }
TOReportTest >> testFailsAlone [

	| text |
	text := self reportWhere: [ :names | #sameFailure ].
	self assert: text lines first equals: '# `B>>#testVictim` fails without any other test'.
	self deny: (text includesSubstring: '```')
]

{ #category : 'tests' }
TOReportTest >> testFound [
	"test1 hides what test2 does, when it runs after it."

	| text |
	text := self reportWhere: [ :names |
			        ((names includes: 'A>>#test2') and: [ (names indexOf: 'A>>#test1') < (names indexOf: 'A>>#test2') ])
				        ifTrue: [ #sameFailure ]
				        ifFalse: [ #passes ] ].
	self assert: text lines first equals: '# `B>>#testVictim` fails after other tests'.
	self assert: text hasLine: 'The victim fails when `A>>#test2` runs before it.'.
	self assert: text hasLine: '- `B>>#testVictim` (the victim)'.
	self assert: text hasLine: '## Tests that hide the failure'.
	self assert: text hasLine: '- `A>>#test1`, right before the victim'.
	self assert: text hasLine: '```smalltalk'
]

{ #category : 'tests' }
TOReportTest >> testNotReproduced [

	self assert: (self reportWhere: [ :names | #passes ]) lines first equals: '# `B>>#testVictim` did not fail again'
]

{ #category : 'tests' }
TOReportTest >> testTwoCulprits [

	self
		assert: (self reportWhere: [ :names |
					 ((names includes: 'A>>#test1') and: [ names includes: 'B>>#test3' ])
						 ifTrue: [ #sameFailure ]
						 ifFalse: [ #passes ] ])
		hasLine: 'The victim fails when these 2 tests run before it, and each of them is needed: `A>>#test1`, `B>>#test3`.'
]

{ #category : 'tests' }
TOReportTest >> testUnstable [

	| count text |
	count := 0.
	text := self reportWhere: [ :names |
			        count := count + 1.
			        count odd
				        ifTrue: [ #sameFailure ]
				        ifFalse: [ #passes ] ].
	self assert: text lines first equals: '# `B>>#testVictim` does not always give the same result'.
	self assert: (text includesSubstring: '1 of 2 times')
]
