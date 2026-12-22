"
I test how TOStateReader compares two states, and how a TODifference says it.
"
Class {
	#name : 'TOStateReaderTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TOStateReaderTest >> descriptionsFrom: lines to: otherLines [

	^ (TOStateReader from: (self stateOf: lines) to: (self stateOf: otherLines) ignoring: (self stateOf: lines)) differences
		  collect: [ :each | each description ]
		  as: Array
]

{ #category : 'private' }
TOStateReaderTest >> stateOf: lines [

	^ String lf join: (lines collect: [ :each | String tab join: each ])
]

{ #category : 'tests' }
TOStateReaderTest >> testAddedAndRemoved [

	self
		assert: (self descriptionsFrom: #( #( 'global' 'A' '1' ) ) to: #( #( 'announcement' 'ClassAdded to B>>#note:'
		       '1' ) ))
		equals: #( 'The global A was removed' 'The subscription of ClassAdded to B>>#note: was added' )
]

{ #category : 'tests' }
TOStateReaderTest >> testChangedMethod [

	self
		assert: (self
				 descriptionsFrom:
				 #( #( 'method' 'A>>#one' 'tests' 'ab 7/7/2003 23:21' 'one ^ 1' )
				    #( 'method' 'A>>#two' 'tests' 'me' 'two ^ 2' ) )
				 to: #( #( 'method' 'A>>#one' 'tests' 'nil' 'one ^ 1' ) #( 'method' 'A>>#two' 'other' 'me' 'two ^ 3' ) ))
		equals:
		#( 'A>>#one: the time stamp "ab 7/7/2003 23:21" became "nil"' 'A>>#two: the protocol "tests" became "other", the source changed' )
]

{ #category : 'tests' }
TOStateReaderTest >> testChangedValue [

	self
		assert: (self
				 descriptionsFrom: #( #( 'global' 'A' '1' ) #( 'variable' 'B>>Mark' 'nil' ) )
				 to: #( #( 'global' 'A' '1' ) #( 'variable' 'B>>Mark' '3' ) ))
		equals: #( 'The variable B>>Mark: the value "nil" became "3"' )
]

{ #category : 'tests' }
TOStateReaderTest >> testEqualStates [

	self assertEmpty: (self descriptionsFrom: #( #( 'global' 'A' '1' ) ) to: #( #( 'global' 'A' '1' ) ))
]

{ #category : 'tests' }
TOStateReaderTest >> testLongValueIsShownWhereItDiffers [

	| before after text |
	before := (String new: 500 withAll: $a) , 'x'.
	after := (String new: 500 withAll: $a) , 'y'.
	text := (self
		         descriptionsFrom: { {
				         'global'.
				         'A'.
				         before } }
		         to: { {
				         'global'.
				         'A'.
				         after } }) first.
	self assert: (text includesSubstring: 'ax"').
	self assert: (text includesSubstring: 'ay"').
	self assert: text size < 200
]

{ #category : 'tests' }
TOStateReaderTest >> testWhatBelongsToANewClassIsOneDifference [

	self
		assert: (self
				 descriptionsFrom: #(  )
				 to: #( #( 'class' 'A' 'Object' ) #( 'class' 'A class' 'Object class' ) #( 'method' 'A>>#one' 'tests' 'me' 'one ^ 1' )
					    #( 'variable' 'A>>Mark' 'nil' ) ))
		equals: #( 'The class A was added' )
]

{ #category : 'tests' }
TOStateReaderTest >> testWhatChangesInEachRunIsLeftOut [

	| differences |
	differences := (TOStateReader
		                from: (self stateOf: #( #( 'global' 'Clock' '1' ) #( 'global' 'A' '1' ) ))
		                to: (self stateOf: #( #( 'global' 'Clock' '2' ) #( 'global' 'A' '2' ) ))
		                ignoring: (self stateOf: #( #( 'global' 'Clock' '3' ) #( 'global' 'A' '1' ) ))) differences.
	self assert: (differences collect: [ :each | each name ] as: Array) equals: #( 'A' )
]
