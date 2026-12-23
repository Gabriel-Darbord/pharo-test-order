"
I say whether two objects hold the same: they have the same class, and what they hold is the same again, as far as it goes.

	TOComparison new is: Semaphore new sameAs: Semaphore new signal

A suite of the user and the suite that a class builds hold two objects for the same test. The name of the test does not always tell which one it is, because two parameters can print the same text. Their `=` does not always tell either: most objects are only equal to themselves. So I look at the variables. I send no message to the objects.

Which object is the same one as another counts too. An array that holds one object twice is not the same as an array that holds two objects, even when these two are alike. So I give each object of one side one partner on the other side, and no other object can have this partner. I keep the partners from one comparison to the next: the tests of a suite can share an object. A comparison that answers false leaves no partners.

Classes, methods, symbols and the environment are the same only when they are the same object. Numbers are only compared by their value. Two blocks are the same when they come from the same place in the code, with the same receiver and the same copied values. When I have compared `limit` pairs of objects, I give up and answer false: then nothing shows that the two are the same.

An object that is on both sides is its own partner, and so are the objects that it holds. It can hold a large part of the image, so I follow only the first ones of these, `sharedLimit` in all.

This is too strict for one case. The parameters of a test can add themselves to a registry, which a class variable keeps, and hold this registry. Then the registry is on both sides, and it holds the parameters of both. For this case there is `is:sameAs:builtAgainAs:`. It does not follow an object that is on both sides. It gives an object that such a shared object holds another partner than itself only when both are held by shared objects, and when the class makes a new one each time that it builds its suite. The third object, from one more suite, shows this: a constant of the class would be there again.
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
		'left',
		'roots',
		'follows'
	],
	#category : 'TestOrder-Record',
	#package : 'TestOrder',
	#tag : 'Record'
}

{ #category : 'private' }
TOComparison >> areSharedPairsOf: anObject newIn: aThirdObject [
	"Look at the pairs of two objects that a shared object holds. It must hold both, and the class must have made the first one for this suite."

	| held suspects others |
	roots ifEmpty: [ ^ true ].
	held := self heldByRoots.
	(self isPartnerMissingIn: held) ifTrue: [ ^ false ].
	suspects := pairs select: [ :each |
		            each first ~~ each second and: [ (held includes: each first) or: [ held includes: each second ] ] ].
	suspects ifEmpty: [ ^ true ].
	others := self class new.
	^ (others isLike: anObject in: aThirdObject) and: [ suspects allSatisfy: [ :each | others hasOtherPartnerFor: each first ] ]
]

{ #category : 'private' }
TOComparison >> does: anObject match: anotherObject [
	"Two objects can hold each other, so a pair that I have seen is taken as the same: if it is not, its first comparison says so."

	| class |
	class := thisContext objectClass: anObject.
	(self isKnownByIdentity: class) ifTrue: [ ^ anObject == anotherObject ].
	class == (thisContext objectClass: anotherObject) ifFalse: [ ^ false ].
	(class includesBehavior: Number) ifTrue: [ ^ self isContentOf: anObject sameAs: anotherObject class: class ].
	((self isFree: anObject in: partners) and: [ self isFree: anotherObject in: owners ]) ifFalse: [
		^ (partners at: anObject ifAbsent: [ nil ]) == anotherObject ].
	anObject == anotherObject ifTrue: [ ^ self doesShare: anObject class: class ].
	self pair: anObject with: anotherObject.
	left := left - 1.
	^ left >= 0 and: [ self isContentOf: anObject sameAs: anotherObject class: class ]
]

{ #category : 'private' }
TOComparison >> doesShare: anObject class: aClass [
	"The object is on both sides. Answer false when an object that it holds has another partner already."

	follows ifFalse: [
			roots add: anObject.
			self pair: anObject with: anObject.
			^ true ].
	sharedLimit > 0 ifFalse: [ ^ true ].
	sharedLimit := sharedLimit - 1.
	self pair: anObject with: anObject.
	^ aClass isBits or: [ self isContentOf: anObject sameAs: anObject class: aClass ]
]

{ #category : 'testing' }
TOComparison >> hasOtherPartnerFor: anObject [

	^ (partners at: anObject ifAbsent: [ anObject ]) ~~ anObject
]

{ #category : 'private' }
TOComparison >> heldByRoots [
	"Answer the objects that are on both sides and what they hold, the nearest ones first, up to my limit."

	| found next |
	found := roots copy.
	next := OrderedCollection withAll: roots.
	[ next isEmpty ] whileFalse: [
			(self partsOf: next removeFirst) do: [ :each |
					((self isKnownByIdentity: (thisContext objectClass: each)) or: [ found includes: each ]) ifFalse: [
							found size >= self heldLimit ifTrue: [ ^ found ].
							found add: each.
							next add: each ] ] ].
	^ found
]

{ #category : 'private' }
TOComparison >> heldLimit [

	^ 10000
]

{ #category : 'initialization' }
TOComparison >> initialize [

	super initialize.
	limit := 100000.
	sharedLimit := 10000.
	follows := true.
	partners := IdentityDictionary new.
	owners := IdentityDictionary new.
	roots := IdentitySet new.
	pairs := OrderedCollection new
]

{ #category : 'comparing' }
TOComparison >> is: anObject sameAs: anotherObject [

	^ self keepPairsWhen: [ self does: anObject match: anotherObject ]
]

{ #category : 'comparing' }
TOComparison >> is: anObject sameAs: anotherObject builtAgainAs: aThirdObject [
	"The first and the third object come from two suites of the same class."

	| isSame |
	follows := false.
	isSame := self keepPairsWhen: [
		          (self does: anObject match: anotherObject) and: [ self areSharedPairsOf: anObject newIn: aThirdObject ] ].
	follows := true.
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

{ #category : 'private' }
TOComparison >> isFree: anObject in: aDictionary [
	"An object that is only held by one on both sides is its own partner until I do not follow these."

	| partner |
	partner := aDictionary at: anObject ifAbsent: [ ^ true ].
	^ follows not and: [ partner == anObject and: [ (roots includes: anObject) not ] ]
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

{ #category : 'private' }
TOComparison >> isLike: anObject in: aThirdObject [

	follows := false.
	^ self keepPairsWhen: [ self does: anObject match: aThirdObject ]
]

{ #category : 'private' }
TOComparison >> isPartnerMissingIn: held [
	"The pairs of earlier comparisons count too: an object can become a shared one later. When I did not see all that the shared objects hold, I cannot say that something is missing there."

	^ held size < self heldLimit and: [
			  held anySatisfy: [ :each |
				  ((held includes: (partners at: each ifAbsent: [ each ])) and: [ held includes: (owners at: each ifAbsent: [ each ]) ]) not ] ]
]

{ #category : 'private' }
TOComparison >> keepPairsWhen: aBlock [
	"Answer the value of the block. When it is false, all is as before."

	| isSame shared oldRoots |
	pairs := OrderedCollection new.
	left := limit.
	shared := sharedLimit.
	oldRoots := roots copy.
	isSame := aBlock value.
	isSame ifFalse: [
			sharedLimit := shared.
			roots := oldRoots.
			pairs reverseDo: [ :each |
					self put: each third at: each first in: partners.
					self put: each fourth at: each second in: owners ] ].
	^ isSame
]

{ #category : 'accessing' }
TOComparison >> limit: anInteger [

	limit := anInteger
]

{ #category : 'private' }
TOComparison >> pair: anObject with: anotherObject [

	pairs add: {
			anObject.
			anotherObject.
			(partners at: anObject ifAbsent: [ nil ]).
			(owners at: anotherObject ifAbsent: [ nil ]) }.
	partners at: anObject put: anotherObject.
	owners at: anotherObject put: anObject
]

{ #category : 'private' }
TOComparison >> partsOf: anObject [

	| class |
	class := thisContext objectClass: anObject.
	class isBits ifTrue: [ ^ #(  ) ].
	^ ((1 to: class instSize) collect: [ :each | thisContext object: anObject instVarAt: each ])
	  , ((1 to: (thisContext objectSize: anObject)) collect: [ :each | thisContext object: anObject basicAt: each ])
]

{ #category : 'private' }
TOComparison >> put: anObject at: aKey in: aDictionary [
	"No object has nil as its partner."

	anObject == nil
		ifTrue: [ aDictionary removeKey: aKey ifAbsent: [ nil ] ]
		ifFalse: [ aDictionary at: aKey put: anObject ]
]
