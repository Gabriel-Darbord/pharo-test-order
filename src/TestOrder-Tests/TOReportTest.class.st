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
TOReportTest >> order [

	^ self orderOf: { ('One' -> #( 'A>>#test1' 'A>>#test2' 'B>>#test3' 'B>>#testVictim' )) }
]

{ #category : 'private' }
TOReportTest >> reportOf: aRun withFailure: aResult where: aBlock [

	| investigation |
	aResult ifNotNil: [ aRun resultOf: aRun order victim put: aResult ].
	investigation := TOInvestigation run: aRun victim: 'B>>#testVictim' oracle: (TOModelOracle rule: aBlock).
	investigation
		repeats: 2;
		explains: false;
		investigate.
	^ (TOReport on: investigation) contents
]

{ #category : 'private' }
TOReportTest >> reportOfRunWithFailureWhere: aBlock [
	"The run says how the victim failed."

	^ self reportOf: (TORun order: self order) withFailure: self failure where: aBlock
]

{ #category : 'private' }
TOReportTest >> reportWhere: aBlock [

	^ self reportOf: (TORun order: self order) withFailure: nil where: aBlock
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
TOReportTest >> testFailsAloneInAnotherWay [

	| text |
	text := self reportWhere: [ :names | names ifEmpty: [ #otherFailure ] ifNotEmpty: [ #sameFailure ] ].
	self assert: text lines first equals: '# `B>>#testVictim` fails after other tests, but the list is not confirmed'.
	self assert: (text includesSubstring: 'The victim alone fails too, in another way.').
	self assert: text hasLine: '- The victim alone: it failed in another way 2 of 2 times.'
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
	self assert: text hasLine: '- `A>>#test1`, right before the victim: the victim passed 2 of 2 times'.
	self assert: text hasLine: '```smalltalk'
]

{ #category : 'tests' }
TOReportTest >> testInterruptedRun [

	| run |
	run := TORun order: self order.
	run interruption: 'the time limit was reached'.
	self
		assert: (self reportOf: run withFailure: nil where: [ :names | #passes ])
		hasLine: '- The run did not come to its end: the time limit was reached'
]

{ #category : 'tests' }
TOReportTest >> testNotConfirmed [
	"Without one of the two tests, the victim fails in another way, so nothing shows that it passes then."

	| text |
	text := self reportWhere: [ :names |
		        #( #passes #otherFailure #sameFailure ) at: (names count: [ :each | #( 'A>>#test1' 'B>>#test3' ) includes: each ]) + 1 ].
	self assert: text lines first equals: '# `B>>#testVictim` fails after other tests, but the list is not confirmed'.
	self assert: text hasLine: '- Without `A>>#test1`, the victim failed in another way 2 of 2 times.'.
	self assert: text hasLine: '## The last list, which is not confirmed'
]

{ #category : 'tests' }
TOReportTest >> testNotReproduced [

	self assert: (self reportWhere: [ :names | #passes ]) lines first equals: '# `B>>#testVictim` did not fail again'
]

{ #category : 'tests' }
TOReportTest >> testNotReproducedButFailed [
	"The victim fails each time, but not as the run says. The report must not say that it passed."

	| text |
	text := self reportOfRunWithFailureWhere: [ :names | names ifEmpty: [ #passes ] ifNotEmpty: [ #otherFailure ] ].
	self assert: text lines first equals: '# `B>>#testVictim` does not fail in the way of the run'.
	self deny: (text includesSubstring: 'The victim passed').
	self assert:
		(text includesSubstring: 'The victim failed each time that the whole list was replayed, but not in the way that the run says').
	self assert: text hasLine: '- The whole list, up to the victim: the victim failed in another way 2 of 2 times.'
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
	self assert: (text includesSubstring: '1 of 2 times').
	self assert: (text includesSubstring: '`testorder cause --image My.image --test ''B>>#testVictim''`')
]

{ #category : 'tests' }
TOReportTest >> testUnstableHider [
	"The report must not say that test1 hides the failure."

	| count text |
	count := 0.
	text := self reportWhere: [ :names |
			        (names includes: 'A>>#test2')
				        ifFalse: [ #passes ]
				        ifTrue: [
						        (names indexOf: 'A>>#test1') > 1
							        ifFalse: [ #sameFailure ]
							        ifTrue: [
									        count := count + 1.
									        count odd
										        ifTrue: [ #passes ]
										        ifFalse: [ #sameFailure ] ] ] ].
	self assert: text lines first equals: '# `B>>#testVictim` fails after other tests'.
	self deny: (text includesSubstring: 'With one of these added to the list, the victim passes').
	self assert: (text includesSubstring: 'the victim failed in the same way 1 of 3 times, passed 2 of 3 times')
]
