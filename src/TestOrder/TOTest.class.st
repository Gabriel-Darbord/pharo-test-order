"
I am one test of an order: I name a test, I do not hold it, so I can speak of the tests of another image.

The class that builds a test is not always the class of the test, and a parametrized test gives several tests with one selector. So I keep the class whose `buildSuite` gives the test (`builderName`), the class of the test (`className`), its `selector`, and its position among the tests of that suite with the same class and selector (`index`). My `label` is what a report shows: the selector, with the parameters if there are some.

	TOTest className: 'SetTest' selector: 'testAdd'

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
		'label'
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
	"Answer the test that a text such as 'SetTest>>#testAdd' names. The # may be missing."

	| parts |
	parts := aString trimBoth splitOn: '>>'.
	parts size = 2 ifFalse: [ TOError signal: aString printString , ' names no test: write it as ClassName>>#testSelector' ].
	^ self className: parts first trimBoth selector: (parts second trimBoth copyWithout: $#)
]

{ #category : 'accessing' }
TOTest >> builderName [

	^ builderName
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
TOTest >> isNamed: aString [
	"The text may leave out the #, and the parameters when it means any of the cases."

	| wanted |
	wanted := aString copyWithout: $#.
	^ wanted = (self name copyWithout: $#) or: [
			  wanted = ('>>' join: {
					   className.
					   selector }) ]
]

{ #category : 'comparing' }
TOTest >> isSameTestAs: aTest [

	^ className = aTest className and: [
		  selector = aTest selector and: [ index = aTest index and: [ builderName = aTest builderName ] ] ]
]

{ #category : 'accessing' }
TOTest >> label [

	^ label
]

{ #category : 'accessing' }
TOTest >> name [
	"The parameters are part of the name, and so is the position when nothing else tells two tests apart."

	^ String streamContents: [ :stream |
			  stream << className << '>>#' << label.
			  (index > 1 and: [ label = selector ]) ifTrue: [ stream << ' (' << index asString << ')' ] ]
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
	label := aString asString
]
