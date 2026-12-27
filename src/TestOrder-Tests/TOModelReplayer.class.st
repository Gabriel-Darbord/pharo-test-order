"
I answer logs from a rule instead of from images, so a test can try many searches at once.

	TOModelReplayer
		steps: #( #( 'time' '1' 'microsecondClockValue' 'A>>#now 3 5' ) )
		rule: [ :name :changes | (changes anySatisfy: [ :each | each kind = 'second' ]) ifTrue: [ #failed ] ifFalse: [ #passed ] ]

The steps are what each test does: the fields of a TOStep. The rule gets the name of a test and the changes around it. It answers `#passed`, `#failed`, `#otherFailure`, `#tookTooLong`, `#skipped`, or `#broke` when the copy stops there.
"
Class {
	#name : 'TOModelReplayer',
	#superclass : 'Object',
	#instVars : [
		'steps',
		'ruleBlock',
		'workers',
		'plans'
	],
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'instance creation' }
TOModelReplayer class >> steps: someFields rule: aBlock [

	^ self new setSteps: someFields rule: aBlock
]

{ #category : 'private' }
TOModelReplayer >> logOf: aPlan [
	"The log is one that a copy of the image could have written."

	| file |
	file := FileSystem memory / 'log.txt'.
	file writeStreamDo: [ :stream | (self write: aPlan on: stream) ifTrue: [ TOImageScript new write: #( 'done' ) on: stream ] ].
	^ TOLog order: aPlan order readFrom: file
]

{ #category : 'accessing' }
TOModelReplayer >> plans [
	"Answer the plans and snippets that I ran."

	^ plans
]

{ #category : 'running' }
TOModelReplayer >> run: aCollection do: aBlock while: aCondition [

	aCollection withIndexDo: [ :each :index |
			aCondition value ifFalse: [ ^ self ].
			plans add: each.
			aBlock value: index value: (self logOf: each) ]
]

{ #category : 'initialization' }
TOModelReplayer >> setSteps: someFields rule: aBlock [

	steps := someFields.
	ruleBlock := aBlock.
	workers := 2.
	plans := OrderedCollection new
]

{ #category : 'running' }
TOModelReplayer >> textsOfSteps: requestLines [

	^ requestLines collect: [ :each | { 'texts' } , (each allButFirst collect: [ :place | 'text of ' , place ]) ]
]

{ #category : 'accessing' }
TOModelReplayer >> workers [

	^ workers
]

{ #category : 'accessing' }
TOModelReplayer >> workers: anInteger [

	workers := anInteger
]

{ #category : 'private' }
TOModelReplayer >> write: aPlan on: aStream [
	"Answer whether the run came to its end."

	| number failures |
	number := 0.
	failures := OrderedCollection new.
	aPlan order suites do: [ :suite |
			| changes |
			changes := aPlan changesOf: suite.
			self
				write: {
						'suite'.
						suite name }
				to: aStream.
			suite tests do: [ :test |
					| kind |
					number := number + 1.
					self
						write: {
								'begin'.
								number }
						to: aStream.
					kind := ruleBlock value: test name value: changes.
					kind = #broke ifTrue: [ ^ false ].
					{
						(#failed -> 'TestFailure').
						(#otherFailure -> 'Error').
						(#tookTooLong -> 'TestTookTooMuchTime') } select: [ :each | each key = kind ] thenDo: [ :each |
							self
								write: {
										'failed'.
										number.
										each value.
										'the text' }
								to: aStream.
							failures add: {
									'failure'.
									number.
									each value.
									'the assertion'.
									'the text' }.
							kind := #failed ].
					self
						write: {
								'end'.
								number.
								kind.
								1 }
						to: aStream ].
			changes do: [ :each | self writeStepsFor: each to: aStream ] ].
	failures do: [ :each | self write: each to: aStream ].
	^ true
]

{ #category : 'private' }
TOModelReplayer >> write: fields to: aStream [

	TOImageScript new write: fields on: aStream
]

{ #category : 'private' }
TOModelReplayer >> writeStepsFor: aChange to: aStream [

	aChange kind = 'watch' ifFalse: [ ^ self ].
	steps select: [ :each | each first = aChange source ] thenDo: [ :each | self write: { 'seen' } , each to: aStream ]
]
