"
I am one test of an order: I name a test, I do not hold it, so I can speak of the tests of another image.

The class that builds a test is not always the class of the test, and a parametrized test gives several tests with one selector. So I keep the class whose `buildSuite` gives the test (`builderName`), the class of the test (`className`), its `selector`, and its position among the tests of that suite with the same class and selector (`index`). My `label` is what a report shows: the selector, with the parameters if there are some.

	TOTest className: 'SetTest' selector: 'testAdd'

A suite can hold two instances of the same test. A class gives one of them each time that it builds its suite, so my `build` says from which of these times I come: 1 for the first one. Two of me with the same place and the same build in one suite are the same instance, which runs twice.

Two of me are the same object only when they are the same place in an order: use `isSameTestAs:` to compare what they name.
"
Class {
	#name : 'TOTest',
	#superclass : 'Object',
	#instVars : [
		'builderName',
		'className',
		'selector',
		'index',
		'label',
		'build'
	],
	#category : 'TestOrder-Orders',
	#package : 'TestOrder',
	#tag : 'Orders'
}

{ #category : 'instance creation' }
TOTest class >> builderName: aBuilderName className: aClassName selector: aSelector index: anInteger label: aString [

	^ self new
		  setBuilderName: aBuilderName
		  className: aClassName
		  selector: aSelector
		  index: anInteger
		  label: aString
]

{ #category : 'instance creation' }
TOTest class >> className: aClassName selector: aSelector [

	^ self
		  builderName: aClassName
		  className: aClassName
		  selector: aSelector
		  index: 1
		  label: aSelector
]

{ #category : 'instance creation' }
TOTest class >> named: aString [
	"Answer the test that a text such as 'SetTest>>#testAdd' names. The # before the selector may be missing. The parameters stay as they are: a block or an array among them can print with these signs too."

	| text start selector |
	text := aString trimBoth.
	start := text indexOfSubCollection: '>>'.
	(start > 0 and: [ (((text allButFirst: start + 1) copyUpTo: $() includesSubstring: '>>') not ]) ifFalse: [
		TOError signal: aString printString , ' names no test: write it as ClassName>>#testSelector' ].
	selector := (text allButFirst: start + 1) trimBoth.
	^ self className: (text first: start - 1) trimBoth selector: ((selector beginsWith: '#')
			   ifTrue: [ selector allButFirst ]
			   ifFalse: [ selector ])
]

{ #category : 'accessing' }
TOTest >> build [

	^ build
]

{ #category : 'accessing' }
TOTest >> build: anInteger [

	build := anInteger
]

{ #category : 'accessing' }
TOTest >> builderName [

	^ builderName
]

{ #category : 'copying' }
TOTest >> builtAfter: tests [
	"Answer me as a test that shares nothing with these: my class builds its suite again for me."

	| builds |
	builds := tests select: [ :each | each builderName = builderName ] thenCollect: [ :each | each build ].
	builds ifEmpty: [ ^ self ].
	^ self copy
		  build: build + builds max;
		  yourself
]

{ #category : 'introspection' }
TOTest >> className [

	^ className
]

{ #category : 'accessing' }
TOTest >> index [

	^ index
]

{ #category : 'comparing' }
TOTest >> isExactlyNamed: aString [
	"The text may leave out only the # before the selector, the number of the instance, and all the parameters together."

	^ self namesInTexts anySatisfy: [ :each |
			  each = aString or: [
					  ('{1}>>{2}' format: {
							   className.
							   (each allButFirst: className size + 3) }) = aString ] ]
]

{ #category : 'comparing' }
TOTest >> isNamed: aString [
	"The text may also leave out each other #. Two tests can then have the same name: see TOOrder>>testsNamed:."

	| wanted |
	wanted := aString copyWithout: $#.
	^ self namesInTexts anySatisfy: [ :each | (each copyWithout: $#) = wanted ]
]

{ #category : 'comparing' }
TOTest >> isSameTestAs: aTest [

	^ className = aTest className and: [
		  selector = aTest selector and: [ index = aTest index and: [ builderName = aTest builderName and: [ build = aTest build ] ] ] ]
]

{ #category : 'accessing' }
TOTest >> label [

	^ label
]

{ #category : 'accessing' }
TOTest >> name [
	"The parameters are part of the name, and so is the number of the instance, when it is not the first one."

	^ build = 1
		  ifTrue: [ self nameOfPlace ]
		  ifFalse: [
				  '{1} (instance {2})' format: {
						  self nameOfPlace.
						  build } ]
]

{ #category : 'accessing' }
TOTest >> nameForFile [
	"Answer a name that every file system takes. Parameters can hold any letter, and be long. So two tests can have the same name for a file."

	| text safe |
	text := (self name copyReplaceAll: '>>#' with: '-') copyReplaceAll: ':' with: '_'.
	safe := String streamContents: [ :stream |
			        text do: [ :each |
					        stream nextPut: ((each isAlphaNumeric and: [ each codePoint < 128 ]) | (each = $_)
							         ifTrue: [ each ]
							         ifFalse: [ $- ]) ] ].
	safe := '-' join: ((safe splitOn: $-) reject: [ :each | each isEmpty ]).
	^ safe first: (120 min: safe size)
]

{ #category : 'private' }
TOTest >> nameOfPlace [
	"The position is a part of it when nothing else tells two tests apart."

	^ String streamContents: [ :stream |
			  stream << className << '>>#' << label.
			  (index > 1 and: [ label = selector ]) ifTrue: [ stream << ' (' << index asString << ')' ] ]
]

{ #category : 'private' }
TOTest >> namesInTexts [
	"Without the number, a text means any instance, and without the parameters it means any of the cases."

	^ {
		  self name.
		  self nameOfPlace.
		  ('{1}>>#{2}' format: {
				   className.
				   selector }) }
]

{ #category : 'printing' }
TOTest >> printOn: aStream [

	aStream nextPutAll: self name
]

{ #category : 'accessing' }
TOTest >> selector [

	^ selector
]

{ #category : 'initialization' }
TOTest >> setBuilderName: aBuilderName className: aClassName selector: aSelector index: anInteger label: aString [

	builderName := aBuilderName asString.
	className := aClassName asString.
	selector := aSelector asString.
	index := anInteger.
	label := aString asString.
	build := 1
]
