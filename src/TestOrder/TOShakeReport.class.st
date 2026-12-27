"
I write which tests of some packages depend on the world around them, as a text in Markdown.

	(TOShakeReport on: aShake) contents

I give one short part for each test. TOCauseReport writes all that is known about one of them.
"
Class {
	#name : 'TOShakeReport',
	#superclass : 'TOMarkdownReport',
	#instVars : [
		'shake'
	],
	#category : 'TestOrder-Use',
	#package : 'TestOrder',
	#tag : 'Use'
}

{ #category : 'instance creation' }
TOShakeReport class >> on: aShake [

	^ self new
		  shake: aShake;
		  yourself
]

{ #category : 'writing' }
TOShakeReport >> countsOfTitles [
	"Answer each cause with the number of its tests, in the order in which the causes are tried. A test can have two of them."

	^ (shake kinds collect: [ :each |
			   each basicNew title -> (shake findings inject: 0 into: [ :sum :search |
					    (search causes anySatisfy: [ :cause | cause change class = each ])
						    ifTrue: [ sum + 1 + search alike size ]
						    ifFalse: [ sum ] ]) ]) select: [ :each | each value > 0 ]
]

{ #category : 'writing' }
TOShakeReport >> shake: aShake [

	shake := aShake
]

{ #category : 'writing' }
TOShakeReport >> writeAnswer [

	self section: 'Answer'.
	self line: ('Of {1} tests, {2} fail when one thing around them changes.' format: {
				 shake order size.
				 shake foundCount }).
	shake findings ifEmpty: [ ^ self ].
	stream lf.
	self countsOfTitles do: [ :each |
			self item: ('{1}: {2}' format: {
						 each key capitalized.
						 each value }) ]
]

{ #category : 'writing' }
TOShakeReport >> writeBroken [

	shake broken ifEmpty: [ ^ self ].
	self section: 'Tests that stopped the run'.
	self line: 'The image stopped while these ran, or the time limit was reached:'.
	stream lf.
	shake broken do: [ :each |
			self item: ('{1}, {2}' format: {
						 (self code: each key name).
						 (each value ifNil: [ 'without a change' ] ifNotNil: [ :change | 'with this: ' , change description ]) }) ]
]

{ #category : 'writing' }
TOShakeReport >> writeCause: aCause of: aSearch [

	self item: ('{1}. {2} The test {3}: {4}' format: {
				 aCause change title capitalized.
				 aCause change description.
				 aCause tally.
				 (self textOf: aCause result) }).
	aCause result assertion ifNotEmpty: [ :assertion | self item: 'Assertion: ' , (self code: assertion) ]
]

{ #category : 'writing' }
TOShakeReport >> writeChance [

	shake chance ifEmpty: [ ^ self ].
	self section: 'Tests for which nothing decides'.
	self line:
		'These failed at least once, with a change or without one. But alone in a fresh copy of the image, no change made them fail in the same way each time. Another test that ran before can be the reason, or processes.'.
	stream lf.
	shake chance do: [ :each |
			self item: ((each baseline isAlwaysPass
					  ifTrue: [ '{1}' ]
					  ifFalse: [ '{1}, which {2} without a change' ]) format: {
						 (self code: each victim name).
						 each baseline }) ]
]

{ #category : 'writing' }
TOShakeReport >> writeDisturbed [

	shake disturbed ifEmpty: [ ^ self ].
	self section: 'Tests that only the change itself makes fail'.
	self line:
		'These failed with a change, and in the same way with one that does the same work but leaves out what should decide. So this is no answer. A test that measures how long something takes is an example.'.
	stream lf.
	shake disturbed do: [ :each | self item: (self code: each victim name) ]
]

{ #category : 'writing' }
TOShakeReport >> writeFailing [

	shake failing ifEmpty: [ ^ self ].
	self section: 'Tests that fail without a change'.
	self line: 'These failed each time when nothing was changed, so they were left out:'.
	stream lf.
	shake failing do: [ :each |
			self item: ('{1}: {2}' format: {
						 (self code: each key name).
						 (self textOf: each value) }) ]
]

{ #category : 'writing' }
TOShakeReport >> writeFinding: aSearch [

	self section: (self code: aSearch victim name).
	aSearch causes do: [ :each | self writeCause: each of: aSearch ].
	aSearch baseline isAlwaysPass ifFalse: [ self item: 'Without a change, the test ' , aSearch baseline printString ].
	aSearch alike ifNotEmpty: [ :tests |
			self item: 'The same change made these tests fail too. Each ran alone, only a few times: '
				, (', ' join: (tests collect: [ :each | self code: each name ])) ]
]

{ #category : 'writing' }
TOShakeReport >> writeKinds [

	self section: 'What was changed'.
	self line:
		'Each test ran under a few changes of each thing that it asks for. A test that is not in the list above can still depend on one of them, in a way that these changes do not show:'.
	stream lf.
	shake kinds do: [ :each | self item: each basicNew title capitalized ]
]

{ #category : 'writing' }
TOShakeReport >> writeOn: aStream [

	stream := aStream.
	self writeTitle.
	self writeRun.
	self writeAnswer.
	shake findings do: [ :each | self writeFinding: each ].
	self writeChance.
	self writeDisturbed.
	self writeBroken.
	self writeFailing.
	self writeKinds
]

{ #category : 'writing' }
TOShakeReport >> writeRun [

	shake lastLog ifNotNil: [ :log |
			log imageVersion ifNotEmpty: [ :text | self item: 'Image: ' , text ].
			log vmVersion ifNotEmpty: [ :text | self item: 'Virtual machine: ' , text ] ].
	self item: ('Packages: {1}' format: { (', ' join: (shake order suites collect: [ :each | self code: each name ])) }).
	self item: ('{1} copies of the image ran, in {2} seconds' format: {
				 shake runs.
				 (shake milliseconds / 1000) rounded })
]

{ #category : 'writing' }
TOShakeReport >> writeTitle [
	"See TOMarkdownReport class>>outputAt:."

	self line: '# Tests that depend on what is around them'.
	stream lf.
	self line: self class thirdLine.
	stream lf
]
