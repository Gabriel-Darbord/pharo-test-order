"
I say whether two objects hold the same: they have the same class, and what they hold is the same again, as far as it goes.

	TOComparison new is: Semaphore new sameAs: Semaphore new signal

A suite of the user and the suite that a class builds hold two objects for the same test. The name of the test does not always tell which one it is, because two parameters can print the same text. Their `=` does not always tell either: most objects are only equal to themselves. So I look at the variables. I send no message to the objects.

Classes, methods, symbols and the environment are the same only when they are the same object. Two blocks are the same when they come from the same place in the code, with the same receiver and the same copied values. When I have compared `limit` pairs of objects, I give up and answer false: then nothing shows that the two are the same.
"
Class {
	#name : 'TOComparison',
	#superclass : 'Object',
	#instVars : [
		'seen',
		'limit'
	],
	#category : 'TestOrder-Record',
	#package : 'TestOrder',
	#tag : 'Record'
}

{ #category : 'initialization' }
TOComparison >> initialize [

	super initialize.
	limit := 100000.
	seen := IdentityDictionary new
]

{ #category : 'comparing' }
TOComparison >> is: anObject sameAs: anotherObject [
	"Two objects can hold each other, so a pair that I have seen is taken as the same: if it is not, its first comparison says so."

	| class pairs |
	anObject == anotherObject ifTrue: [ ^ true ].
	class := thisContext objectClass: anObject.
	(class == (thisContext objectClass: anotherObject) and: [ (self isKnownByIdentity: class) not ]) ifFalse: [ ^ false ].
	pairs := seen at: anObject ifAbsentPut: [ IdentitySet new ].
	(pairs includes: anotherObject) ifTrue: [ ^ true ].
	pairs add: anotherObject.
	limit := limit - 1.
	^ limit >= 0 and: [ self isContentOf: anObject sameAs: anotherObject class: class ]
]

{ #category : 'private' }
TOComparison >> isContentOf: anObject sameAs: anotherObject class: aClass [
	"A block holds the context that made it, which is never the same twice."

	| size left |
	size := thisContext objectSize: anObject.
	size = (thisContext objectSize: anotherObject) ifFalse: [ ^ false ].
	left := (aClass includesBehavior: BlockClosure)
		        ifTrue: [ aClass allInstVarNames indexOf: #outerContext ]
		        ifFalse: [ 0 ].
	1 to: aClass instSize do: [ :each |
			(each = left or: [
				 self is: (thisContext object: anObject instVarAt: each) sameAs: (thisContext object: anotherObject instVarAt: each) ])
				ifFalse: [ ^ false ] ].
	1 to: size do: [ :each |
			(self is: (thisContext object: anObject basicAt: each) sameAs: (thisContext object: anotherObject basicAt: each)) ifFalse: [
				^ false ] ].
	^ true
]

{ #category : 'testing' }
TOComparison >> isKnownByIdentity: aClass [

	^ aClass isImmediateClass or: [
			  {
				  Symbol.
				  Behavior.
				  CompiledCode.
				  self class environment class.
				  Package.
				  Process } anySatisfy: [ :each | aClass includesBehavior: each ] ]
]

{ #category : 'accessing' }
TOComparison >> limit: anInteger [

	limit := anInteger
]
