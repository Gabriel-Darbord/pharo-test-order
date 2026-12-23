"
I compare two states of an image, as TOImageScript wrote them.

	(TOStateReader from: textWithout to: textWith ignoring: textWithoutAgain) differences

Some things differ each time, such as a cache or a clock. The third text is the first state, written by another run: what differs between these two says nothing about the culprit, and I leave it out.
"
Class {
	#name : 'TOStateReader',
	#superclass : 'Object',
	#instVars : [
		'first',
		'second',
		'noise'
	],
	#category : 'TestOrder-Explain',
	#package : 'TestOrder',
	#tag : 'Explain'
}

{ #category : 'instance creation' }
TOStateReader class >> from: aText to: anotherText ignoring: thirdText [

	^ self new
		  setFirst: aText second: anotherText noise: thirdText;
		  yourself
]

{ #category : 'comparing' }
TOStateReader >> differences [
	"What belongs to a class that is only in one state is not told apart from the class."

	| before after ignored added found classes |
	before := self linesOf: first notIn: second.
	after := self linesOf: second notIn: first.
	ignored := ((self linesOf: first notIn: noise) keys , (self linesOf: noise notIn: first) keys) asSet.
	added := after keys reject: [ :each | before includesKey: each ].
	found := before keys , added reject: [ :each | ignored includes: each ] thenCollect: [ :each |
			         TODifference
				         kind: each first
				         name: each second
				         before: (before at: each ifAbsent: [ nil ])
				         after: (after at: each ifAbsent: [ nil ]) ].
	classes := (found select: [ :each | each kind = 'class' and: [ each isAdded or: [ each isRemoved ] ] ])
		           collect: [ :each | each name ]
		           as: Set.
	^ (found reject: [ :each |
			   (#( 'method' 'variable' 'variable contents' ) includes: each kind)
				   ifTrue: [ classes includes: each className ]
				   ifFalse: [ each kind = 'class' and: [ (each name endsWith: ' class') and: [ classes includes: each className ] ] ] ])
		  asArray
]

{ #category : 'private' }
TOStateReader >> linesOf: lines notIn: otherLines [
	"Answer the fields of these lines, by their kind and name, in the order of the lines."

	| others found |
	others := otherLines asSet.
	found := OrderedDictionary new.
	lines do: [ :each |
			(others includes: each) ifFalse: [
					| fields |
					fields := (each splitOn: Character tab) collect: [ :field | TOImageScript new decode: field ].
					fields size > 1 ifTrue: [
							found
								at: {
										fields first.
										fields second }
								put: (fields allButFirst: 2) ] ] ].
	^ found
]

{ #category : 'initialization' }
TOStateReader >> setFirst: aText second: anotherText noise: thirdText [

	first := aText lines.
	second := anotherText lines.
	noise := thirdText lines
]
