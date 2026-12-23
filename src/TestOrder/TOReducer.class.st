"
I make a collection of units smaller as long as it keeps a property. A unit is anything: a package, a class, a test, a difference between two images.

	(TOReducer firstOf: [ :candidates | candidates findFirst: [ :each | each includes: 3 ] ]) reduce: #( 1 2 3 4 5 )

My block is given several candidates at once, and answers the index of the first one that has the property, or 0. So the one who gives the block can try them at the same time, in several images.

I am the ddmin algorithm of Zeller and Hildebrandt (Simplifying and Isolating Failure-Inducing Input, 2002): I cut the units in parts, keep a part that has the property, or else leave out a part, and cut finer when neither works. I end when no single unit can be left out. That is all I promise: another collection, even a shorter one, can have the property too.
"
Class {
	#name : 'TOReducer',
	#superclass : 'Object',
	#instVars : [
		'firstOf'
	],
	#category : 'TestOrder-Search',
	#package : 'TestOrder',
	#tag : 'Search'
}

{ #category : 'instance creation' }
TOReducer class >> firstOf: aBlock [

	^ self new
		  firstOf: aBlock;
		  yourself
]

{ #category : 'accessing' }
TOReducer >> firstOf: aBlock [

	firstOf := aBlock
]

{ #category : 'private' }
TOReducer >> join: parts [

	^ Array streamContents: [ :stream | parts do: [ :each | stream nextPutAll: each ] ]
]

{ #category : 'reducing' }
TOReducer >> reduce: aCollection [
	"The collection must have the property. The answer keeps the order of the units."

	| units count |
	units := aCollection asArray.
	count := 2.
	[ units size > 1 ] whileTrue: [
			| parts complements index |
			count := count min: units size.
			parts := self split: units into: count.
			complements := count = 2
				               ifTrue: [ #(  ) ]
				               ifFalse: [ (1 to: count) collect: [ :each | self join: (parts copyWithoutIndex: each) ] ].
			index := firstOf value: parts , complements.
			(index = 0 and: [ count = units size ]) ifTrue: [ ^ units ].
			index = 0 ifTrue: [ count := count * 2 ].
			index > count ifTrue: [
					units := complements at: index - count.
					count := count - 1 max: 2 ].
			(index between: 1 and: count) ifTrue: [
					units := parts at: index.
					count := 2 ] ].
	^ units
]

{ #category : 'private' }
TOReducer >> split: units into: count [
	"The parts have the same size, or differ by one."

	^ (1 to: count) collect: [ :each | units copyFrom: (each - 1) * units size // count + 1 to: each * units size // count ]
]
