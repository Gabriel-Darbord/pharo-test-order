"
I say whether two objects hold the same: they have the same class, and what they hold is the same again, as far as it goes.

	TOComparison new is: Semaphore new sameAs: Semaphore new signal

A suite of the user and the suite that a class builds hold two objects for the same test. The name of the test does not always tell which one it is, because two parameters can print the same text. Their `=` does not always tell either: most objects are only equal to themselves. So I look at the variables. I send no message to the objects.

Which object is the same one as another counts too. An array that holds one object twice is not the same as an array that holds two objects, even when these two are alike. So I give each object of one side one partner on the other side, and no other object can have this partner. I keep the partners from one comparison to the next: the tests of a suite can share an object. A comparison that answers false leaves no partners.

Classes, methods, symbols and the environment are the same only when they are the same object. Numbers are only compared by their value. Two blocks are the same when they come from the same place in the code, with the same receiver and the same copied values. When I have compared `limit` pairs of objects, I give up and answer false: then nothing shows that the two are the same.

An object that is on both sides is its own partner, and so are the objects that it holds. It can hold a large part of the image, so I follow only the first ones of these, `sharedLimit` in all.
"
Class {
	#name : 'TOComparison',
	#superclass : 'Object',
	#instVars : [
		'limit',
		'partners',
		'owners',
		'pairs',
		'sharedLimit',
		'left'
	],
	#category : 'TestOrder-Record',
	#package : 'TestOrder',
	#tag : 'Record'
}

{ #category : 'private' }
TOComparison >> does: anObject match: anotherObject [
	"Two objects can hold each other, so a pair that I have seen is taken as the same: if it is not, its first comparison says so."

	| class |
	class := thisContext objectClass: anObject.
	(self isKnownByIdentity: class) ifTrue: [ ^ anObject == anotherObject ].
	class == (thisContext objectClass: anotherObject) ifFalse: [ ^ false ].
	(class includesBehavior: Number) ifTrue: [ ^ self isContentOf: anObject sameAs: anotherObject class: class ].
	(partners includesKey: anObject) ifTrue: [ ^ (partners at: anObject) == anotherObject ].
	(owners includesKey: anotherObject) ifTrue: [ ^ false ].
	anObject == anotherObject ifTrue: [ ^ self doesShare: anObject class: class ].
	self pair: anObject with: anotherObject.
	left := left - 1.
	^ left >= 0 and: [ self isContentOf: anObject sameAs: anotherObject class: class ]
]

{ #category : 'private' }
TOComparison >> doesShare: anObject class: aClass [
	"The object is on both sides. Answer false when an object that it holds has another partner already."

	sharedLimit > 0 ifFalse: [ ^ true ].
	sharedLimit := sharedLimit - 1.
	self pair: anObject with: anObject.
	^ aClass isBits or: [ self isContentOf: anObject sameAs: anObject class: aClass ]
]

{ #category : 'initialization' }
TOComparison >> initialize [

	super initialize.
	limit := 100000.
	sharedLimit := 10000.
	partners := IdentityDictionary new.
	owners := IdentityDictionary new.
	pairs := OrderedCollection new
]

{ #category : 'comparing' }
TOComparison >> is: anObject sameAs: anotherObject [

	| isSame |
	pairs := OrderedCollection new.
	left := limit.
	isSame := self does: anObject match: anotherObject.
	isSame ifFalse: [
			pairs do: [ :each |
					partners removeKey: each key.
					owners removeKey: each value ] ].
	^ isSame
]

{ #category : 'private' }
TOComparison >> isContentOf: anObject sameAs: anotherObject class: aClass [
	"A block holds the context that made it, which is never the same twice."

	| size skipped |
	size := thisContext objectSize: anObject.
	size = (thisContext objectSize: anotherObject) ifFalse: [ ^ false ].
	skipped := (aClass includesBehavior: BlockClosure)
		           ifTrue: [ aClass allInstVarNames indexOf: #outerContext ]
		           ifFalse: [ 0 ].
	1 to: aClass instSize do: [ :each |
			(each = skipped or: [
				 self does: (thisContext object: anObject instVarAt: each) match: (thisContext object: anotherObject instVarAt: each) ])
				ifFalse: [ ^ false ] ].
	1 to: size do: [ :each |
			(self does: (thisContext object: anObject basicAt: each) match: (thisContext object: anotherObject basicAt: each)) ifFalse: [
				^ false ] ].
	^ true
]

{ #category : 'testing' }
TOComparison >> isKnownByIdentity: aClass [

	^ aClass isImmediateClass or: [
			  {
				  UndefinedObject.
				  Boolean.
				  Symbol.
				  Behavior.
				  CompiledCode.
				  Context.
				  self class environment class.
				  Package.
				  Process } anySatisfy: [ :each | aClass includesBehavior: each ] ]
]

{ #category : 'accessing' }
TOComparison >> limit: anInteger [

	limit := anInteger
]

{ #category : 'private' }
TOComparison >> pair: anObject with: anotherObject [

	partners at: anObject put: anotherObject.
	owners at: anotherObject put: anObject.
	pairs add: anObject -> anotherObject
]
