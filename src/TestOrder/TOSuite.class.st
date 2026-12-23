"
I am the part of an order between two suite limits. My tests run one after the other and share their resources, which are reset when I end. Pharo's command line runs one suite for each package, so my `name` is then the name of a package.

	TOSuite named: 'Collections-Tests' tests: { TOTest className: 'SetTest' selector: 'testAdd' }

My `resources` are the names of the resource classes that a recorded run used. They are there to be read: a replay asks the tests it runs for theirs. My `seed` is the one that the run printed or used for me, or nil. It is there to be read too: my tests are already in the order in which they ran.
"
Class {
	#name : 'TOSuite',
	#superclass : 'Object',
	#instVars : [
		'name',
		'tests',
		'resources',
		'seed'
	],
	#category : 'TestOrder-Orders',
	#package : 'TestOrder',
	#tag : 'Orders'
}

{ #category : 'instance creation' }
TOSuite class >> named: aString tests: aCollection [

	^ self named: aString tests: aCollection resources: #(  )
]

{ #category : 'instance creation' }
TOSuite class >> named: aString tests: aCollection resources: resourceNames [

	^ self new setName: aString tests: aCollection resources: resourceNames
]

{ #category : 'accessing' }
TOSuite >> classNames [
	"Each class once, in the order of its first test."

	^ (tests collect: [ :each | each className ] as: OrderedCollection) removeDuplicates asArray
]

{ #category : 'testing' }
TOSuite >> isEmpty [

	^ tests isEmpty
]

{ #category : 'accessing' }
TOSuite >> name [

	^ name
]

{ #category : 'printing' }
TOSuite >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << name << ', ' << tests size asString << ' tests)'
]

{ #category : 'copying' }
TOSuite >> reject: aBlock [

	^ self withTests: (tests reject: aBlock)
]

{ #category : 'accessing' }
TOSuite >> resources [

	^ resources
]

{ #category : 'accessing' }
TOSuite >> seed [

	^ seed
]

{ #category : 'accessing' }
TOSuite >> seed: anInteger [

	seed := anInteger
]

{ #category : 'copying' }
TOSuite >> select: aBlock [

	^ self withTests: (tests select: aBlock)
]

{ #category : 'initialization' }
TOSuite >> setName: aString tests: aCollection resources: resourceNames [

	name := aString asString.
	tests := aCollection asArray.
	resources := resourceNames asArray
]

{ #category : 'accessing' }
TOSuite >> tests [

	^ tests
]

{ #category : 'copying' }
TOSuite >> withTests: aCollection [

	^ (self class named: name tests: aCollection resources: resources)
		  seed: seed;
		  yourself
]
