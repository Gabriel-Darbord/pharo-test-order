"
I test how TOShake goes through many tests in few copies of an image, and what TOShakeReport says of it.
"
Class {
	#name : 'TOShakeTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TOShakeTest >> shake: names where: aBlock [
	"Each test looks at the clock two times. Each copy runs three suites at most."

	| shake replayer |
	replayer := TOModelReplayer
		            steps:
		            #( #( 'time' '1' 'microsecondClockValue' 'A>>#one 1 1' ) #( 'time' '2' 'microsecondClockValue'
		                  'A>>#two 1 1' ) )
		            rule: aBlock.
	shake := TOShake on: replayer.
	shake
		batchSize: 3;
		repeats: 2;
		shake: (self orderOf: { ('My-Tests' -> names) }).
	^ shake
]

{ #category : 'tests' }
TOShakeTest >> testBreaksUnderAChange [
	"The test that stopped the copy gets another chance, as the first one of a new copy. The tests after it run too."

	| shake |
	shake := self shake: #( 'A>>#testOne' 'A>>#testTwo' 'A>>#testThree' ) where: [ :name :changes |
			         (name = 'A>>#testTwo' and: [ changes anySatisfy: [ :each | each kind = 'midnight' ] ])
				         ifTrue: [ #broke ]
				         ifFalse: [
						         (name = 'A>>#testThree' and: [ changes anySatisfy: [ :each | each kind = 'digits' ] ])
							         ifTrue: [ #failed ]
							         ifFalse: [ #passed ] ] ].
	self
		assert: (shake broken collect: [ :each | each key name -> each value kind ] as: Array)
		equals: { ('A>>#testTwo' -> 'midnight') }.
	self assert: (shake findings collect: [ :each | each victim name ] as: Array) equals: #( 'A>>#testThree' )
]

{ #category : 'tests' }
TOShakeTest >> testBreaksWithoutAChange [

	| shake |
	shake := self shake: #( 'A>>#testOne' 'A>>#testTwo' 'A>>#testThree' ) where: [ :name :changes |
			         name = 'A>>#testTwo'
				         ifTrue: [ #broke ]
				         ifFalse: [ #passed ] ].
	self assert: (shake broken collect: [ :each | each key name -> each value ] as: Array) equals: { ('A>>#testTwo' -> nil) }.
	self assert: ((TOShakeReport on: shake) contents includesSubstring: '- `A>>#testTwo`, without a change')
]

{ #category : 'tests' }
TOShakeTest >> testDisturbed [
	"The test fails with the change and with its control."

	| shake |
	shake := self shake: #( 'A>>#testOne' ) where: [ :name :changes |
			         (changes anySatisfy: [ :each | each kind = 'digits' and: [ each value beginsWith: '6' ] ])
				         ifTrue: [ #failed ]
				         ifFalse: [ #passed ] ].
	self assertEmpty: shake findings.
	self assertEmpty: shake chance.
	self assert: (shake disturbed collect: [ :each | each victim name ] as: Array) equals: #( 'A>>#testOne' ).
	self assert: ((TOShakeReport on: shake) contents includesSubstring: '## Tests that only the change itself makes fail')
]

{ #category : 'tests' }
TOShakeTest >> testFailsWithoutAChange [
	"It is left out, and so is a test that was skipped."

	| shake |
	shake := self shake: #( 'A>>#testOne' 'A>>#testTwo' 'A>>#testThree' ) where: [ :name :changes |
			         name = 'A>>#testTwo'
				         ifTrue: [ #failed ]
				         ifFalse: [
						         name = 'A>>#testThree'
							         ifTrue: [ #skipped ]
							         ifFalse: [ #passed ] ] ].
	self assert: (shake failing collect: [ :each | each key name ] as: Array) equals: #( 'A>>#testTwo' ).
	self assert: (self namesOf: shake skipped) equals: #( 'A>>#testThree' ).
	self assertEmpty: shake findings
]

{ #category : 'tests' }
TOShakeTest >> testFinds [

	| shake text |
	shake := self shake: #( 'A>>#testOne' 'A>>#testTwo' ) where: [ :name :changes |
			         (name = 'A>>#testTwo' and: [ changes anySatisfy: [ :each | each kind = 'digits' ] ])
				         ifTrue: [ #failed ]
				         ifFalse: [ #passed ] ].
	self assert: (shake findings collect: [ :each | each victim name ] as: Array) equals: #( 'A>>#testTwo' ).
	self assertEmpty: shake chance.
	text := (TOShakeReport on: shake) contents.
	self
		assertCollection: text lines
		includesAll: #( 'Of 2 tests, 1 fail when one thing around them changes.'
			   '- The last digits of the clock: 1' '## `A>>#testTwo`' )
]

{ #category : 'tests' }
TOShakeTest >> testKindsToLeaveOut [

	| shake |
	shake := TOShake on: (TOModelReplayer steps: #( #( 'time' '1' 'microsecondClockValue' 'A>>#one 1 1' ) ) rule: [ :name :changes |
				          (changes anySatisfy: [ :each | each kind = 'digits' ])
					          ifTrue: [ #failed ]
					          ifFalse: [ #passed ] ]).
	shake
		kinds: (TOChange kinds copyWithout: TOClockDigitsChange);
		shake: (self orderOf: { ('My-Tests' -> #( 'A>>#testOne' )) }).
	self assertEmpty: shake findings
]

{ #category : 'tests' }
TOShakeTest >> testManyTestsWithOneCause [
	"The first test of the class gets a whole search. The others run three times only, and one that does not fail then gets a search of its own."

	| shake alone |
	alone := 0.
	shake := self shake: #( 'A>>#testOne' 'A>>#testTwo' 'A>>#testThree' 'B>>#testFour' ) where: [ :name :changes |
			         ((changes anySatisfy: [ :each | each kind = 'digits' ]) and: [
				          name ~= 'A>>#testThree' or: [ (alone := alone + 1) <= 2 or: [ alone > 4 ] ] ])
				         ifTrue: [ #failed ]
				         ifFalse: [ #passed ] ].
	self assert: (shake findings collect: [ :each | each victim name -> (self namesOf: each alike) ] as: Array) equals: {
			('A>>#testOne' -> #( 'A>>#testTwo' )).
			('A>>#testThree' -> #(  )).
			('B>>#testFour' -> #(  )) }.
	self assert: shake foundCount equals: 4.
	self
		assertCollection: (TOShakeReport on: shake) contents lines
		includesAll: #( 'Of 4 tests, 4 fail when one thing around them changes.'
			   '- The last digits of the clock: 4' '- The same change made these tests fail too. Each ran alone, only a few times: `A>>#testTwo`' )
]

{ #category : 'tests' }
TOShakeTest >> testNothingDecides [
	"The test fails under a change among the others, but never alone."

	| count shake |
	count := 0.
	shake := self shake: #( 'A>>#testOne' ) where: [ :name :changes |
			         ((changes anySatisfy: [ :each | each kind = 'digits' ]) and: [ (count := count + 1) = 1 ])
				         ifTrue: [ #failed ]
				         ifFalse: [ #passed ] ].
	self assertEmpty: shake findings.
	self assert: (shake chance collect: [ :each | each victim name ] as: Array) equals: #( 'A>>#testOne' ).
	self assert: ((TOShakeReport on: shake) contents includesSubstring: '## Tests for which nothing decides')
]
