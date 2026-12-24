"
I am what a test asked the world for during one run, as a list of steps.

	(aSight stepsOf: 'time') size
	aSight temporaryNames

The kinds of changes read me to choose what they try: see TOChange class>>candidatesFrom:.
"
Class {
	#name : 'TOSight',
	#superclass : 'Object',
	#instVars : [
		'steps',
		'counts',
		'other'
	],
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'accessing' }
TOSight >> add: aStep [

	steps add: aStep
]

{ #category : 'accessing' }
TOSight >> countOf: aSource [

	^ counts at: aSource ifAbsent: [ 0 ]
]

{ #category : 'accessing' }
TOSight >> countOf: aSource put: anInteger [

	counts at: aSource put: anInteger
]

{ #category : 'accessing' }
TOSight >> detailsOf: aSource [
	"Answer each detail once, in the order in which the test came to them."

	^ ((self stepsOf: aSource) collect: [ :each | each detail ] as: OrderedCollection) removeDuplicates asArray
]

{ #category : 'accessing' }
TOSight >> firstPlaces: aSource limit: anInteger [

	| found |
	found := self placesToTry: aSource.
	^ found first: (anInteger min: found size)
]

{ #category : 'initialization' }
TOSight >> initialize [

	super initialize.
	steps := OrderedCollection new.
	counts := Dictionary new
]

{ #category : 'testing' }
TOSight >> isAbsolute: aPath [

	^ (aPath beginsWith: '/') or: [ aPath size > 1 and: [ aPath second = $: ] ]
]

{ #category : 'accessing' }
TOSight >> methodsWithSends [
	"The key of a send starts with the name of the method. Its last two words are numbers."

	^ ((self stepsOf: 'send') collect: [ :each | ' ' join: ((each key splitOn: Character space) allButLast: 2) ] as: OrderedCollection)
		  removeDuplicates asArray
]

{ #category : 'private' }
TOSight >> nameInTemporaryFolder: aPath [
	"See TOChangeScript>>makePlaceForTemporaryFiles. Answer nil for a path that is somewhere else."

	| path mark index |
	path := aPath copyReplaceAll: '\' with: '/'.
	mark := '/temporary files/'.
	index := path findString: mark.
	^ index = 0
		  ifTrue: [ nil ]
		  ifFalse: [ path allButFirst: index + mark size - 1 ]
]

{ #category : 'testing' }
TOSight >> needsOneImage [
	"Answer whether two copies that run the test at the same time can disturb each other: they use the same port, or the test makes a file that is not in the folder that I gave to the copy."

	^ ((self detailsOf: 'port') copyWithout: '0') isNotEmpty or: [
		  self stepsOnFiles anySatisfy: [ :each |
			  each isWriting and: [ each isOnMissingFile and: [ (self nameInTemporaryFolder: each path) isNil and: [ self isAbsolute: each path ] ] ] ] ]
]

{ #category : 'accessing' }
TOSight >> other: aSight [
	"Another run of the same test. A name that both of them have is always the same one."

	other := aSight
]

{ #category : 'accessing' }
TOSight >> placesToTry: aSource [
	"A loop comes to the same place many times. Then the first two times and the last one are enough."

	| groups |
	groups := (self stepsOf: aSource) groupedBy: [ :each | each placeInCode ].
	^ (groups values
		   flatCollect: [ :each |
				   each size < 4
					   ifTrue: [ each asArray ]
					   ifFalse: [
							   {
								   each first.
								   each second.
								   each last } ] ]
		   as: Array) sort: [ :a :b | a number <= b number ]
]

{ #category : 'testing' }
TOSight >> sees: aSource [

	^ (self countOf: aSource) > 0
]

{ #category : 'accessing' }
TOSight >> stepsOf: aSource [

	^ (steps select: [ :each | each source = aSource ]) asArray
]

{ #category : 'accessing' }
TOSight >> stepsOnFiles [

	^ (self stepsOf: 'time') select: [ :each | each isOnFile ]
]

{ #category : 'accessing' }
TOSight >> stepsOnTemporaryName: aName [
	"Answer the steps that use this file or folder, or something in it."

	^ self stepsOnFiles select: [ :each |
		  (self nameInTemporaryFolder: each path)
			  ifNil: [ false ]
			  ifNotNil: [ :name | name = aName or: [ name beginsWith: aName , '/' ] ] ]
]

{ #category : 'accessing' }
TOSight >> temporaryNames [
	"Answer the files and folders that the test makes in the folder for temporary files and that have the same name in each run, as paths that start there. A file in a folder that I name too is left out."

	| names |
	names := self temporaryNamesMade intersection: (other ifNil: [ #(  ) ] ifNotNil: [ other temporaryNamesMade ]).
	^ names reject: [ :each | names anySatisfy: [ :folder | each beginsWith: folder , '/' ] ]
]

{ #category : 'accessing' }
TOSight >> temporaryNamesMade [

	^ ((self stepsOnFiles select: [ :each | each isWriting and: [ each isOnMissingFile ] ])
		   collect: [ :each | self nameInTemporaryFolder: each path ]
		   as: OrderedCollection) copyWithout: nil
]
