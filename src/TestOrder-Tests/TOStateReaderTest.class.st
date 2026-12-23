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
TOStateReaderTest >> testContents [
	"The number tells that something changed. The text of the variable does not show it, and the one of the global does."

	| before after differences |
	before := self stateOf:
		          #( #( 'variable' 'A>>Mark' 'B(1)' ) #( 'variable contents' 'A>>Mark' '1' ) #( 'global' 'C' 'D(1)' )
		             #( 'global contents' 'C' '1' ) ).
	after := self stateOf:
		         #( #( 'variable' 'A>>Mark' 'B(1)' ) #( 'variable contents' 'A>>Mark' '2' ) #( 'global' 'C' 'D(2)' )
		            #( 'global contents' 'C' '2' ) ).
	differences := (TOStateReader from: before to: after ignoring: before) differences.
	self assert: (differences collect: [ :each | each kind ]) equals: #( 'variable contents' 'global' 'global contents' ).
	self
		assert: differences first description
		equals: 'The variable A>>Mark: something in its value changed, too far inside to show it here'.
	self assert: (differences third isPartOf: differences second).
	self deny: (differences first isPartOf: differences second).
	differences do: [ :each | self assert: each isUndoable ]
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
TOStateReaderTest >> testNumberOfContents [
	"Two objects that hold the same have the same number, whatever the order in a hashed collection."

	| script chain table other |
	script := TOImageScript new.
	chain := [ :end | (1 to: 20) inject: end into: [ :found :each | each -> found ] ].
	self assert: (script numberOfContents: (chain value: 'end')) equals: (script numberOfContents: (chain value: 'end' copy)).
	self deny: (script numberOfContents: (chain value: 'end')) equals: (script numberOfContents: (chain value: 'and')).
	table := Dictionary new.
	other := Dictionary new: 100.
	1 to: 50 do: [ :each | table at: each asString put: each ].
	50 to: 1 by: -1 do: [ :each | other at: each asString put: each ].
	self assert: (script numberOfContents: table) equals: (script numberOfContents: other).
	other at: '30' put: 31.
	self deny: (script numberOfContents: table) equals: (script numberOfContents: other)
]

{ #category : 'tests' }
TOStateReaderTest >> testRestoreContents [
	"All that a value holds is put back, with the same objects."

	| script table chain text graph |
	script := TOImageScript new.
	text := 'end' copy.
	chain := (1 to: 20) inject: text into: [ :found :each | each -> found ].
	table := Dictionary new.
	table at: 0 put: chain.
	graph := IdentityDictionary new.
	script rememberContentsOf: table in: graph.
	text at: 1 put: $a.
	chain value value value: 'nothing'.
	2 to: 100 do: [ :each | table at: each put: each ].
	graph keysAndValuesDo: [ :object :contents | script restoreContents: contents of: object ].
	self assert: table size equals: 1.
	self assert: (table at: 0) identicalTo: chain.
	self assert: ((1 to: 20) inject: chain into: [ :found :each | found value ]) equals: 'end'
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
