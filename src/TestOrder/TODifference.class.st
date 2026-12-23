"
I am one thing that is not the same in two states of an image: a method, a class, a variable, a global, a package or a subscription to the system announcements.

My `kind` and my `name` say what I am about. `before` and `after` are the fields that TOImageScript wrote about it, or nil where the thing is not there. `description` says what changed, for a reader:

	MCMockClassA>>#one: time stamp 'ab 7/7/2003 23:21' became 'nil'

The state shows the value of a variable or a global down to some depth, and has one number for all that the value holds. When this number changed, my kind ends with ` contents`. Then I can only say that something in the value changed.
"
Class {
	#name : 'TODifference',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'name',
		'before',
		'after'
	],
	#category : 'TestOrder-Explain',
	#package : 'TestOrder',
	#tag : 'Explain'
}

{ #category : 'instance creation' }
TODifference class >> kind: aString name: anotherString before: fieldsBefore after: fieldsAfter [

	^ self new
		  setKind: aString
		  name: anotherString
		  before: fieldsBefore
		  after: fieldsAfter
]

{ #category : 'accessing' }
TODifference >> after [

	^ after
]

{ #category : 'accessing' }
TODifference >> after: fields [

	after := fields
]

{ #category : 'private' }
TODifference >> aspects [
	"Answer a name for each field."

	self isMethod ifTrue: [ ^ #( 'protocol' 'time stamp' 'source' ) ].
	kind = 'class' ifTrue: [ ^ #( 'superclass' 'layout' 'slots' 'class variables' 'traits' 'package and tag' 'comment' ) ].
	kind = 'package' ifTrue: [ ^ #( 'tags' ) ].
	kind = 'announcement' ifTrue: [ ^ #( 'number' ) ].
	^ #( 'value' )
]

{ #category : 'accessing' }
TODifference >> before [

	^ before
]

{ #category : 'accessing' }
TODifference >> before: fields [

	before := fields
]

{ #category : 'introspection' }
TODifference >> className [
	"Answer the name of the class that I belong to, without its side."

	| text |
	text := (name copyReplaceAll: '>>' with: String lf) lines first.
	^ text copyReplaceAll: ' class' with: ''
]

{ #category : 'accessing' }
TODifference >> description [

	self isContents ifTrue: [ ^ self title , ': something in its value changed, too far inside to show it here' ].
	^ String streamContents: [ :stream |
			  stream << self title.
			  self isAdded
				  ifTrue: [ stream << ' was added' ]
				  ifFalse: [
						  self isRemoved
							  ifTrue: [ stream << ' was removed' ]
							  ifFalse: [
									  stream << ': '.
									  self writeChangesOn: stream ] ] ]
]

{ #category : 'testing' }
TODifference >> isAdded [

	^ before isNil
]

{ #category : 'testing' }
TODifference >> isContents [
	"I say that something changed in a value, below what the state shows of it."

	^ kind endsWith: ' contents'
]

{ #category : 'testing' }
TODifference >> isMethod [

	^ kind = 'method'
]

{ #category : 'testing' }
TODifference >> isPartOf: aDifference [
	"The state has two lines for one variable: the text of its value, and one number for all that the value holds."

	^ self isContents and: [ aDifference name = name and: [ kind = (aDifference kind , ' contents') ] ]
]

{ #category : 'testing' }
TODifference >> isRemoved [

	^ after isNil
]

{ #category : 'testing' }
TODifference >> isUndoable [
	"A class whose definition changed, a class that was removed and a package cannot be put back without compiling, which changes more than what is undone."

	^ self isContents or: [
		  (#( 'method' 'variable' 'global' 'announcement' ) includes: kind) or: [ kind = 'class' and: [ self isAdded ] ] ]
]

{ #category : 'accessing' }
TODifference >> kind [

	^ kind
]

{ #category : 'accessing' }
TODifference >> name [

	^ name
]

{ #category : 'accessing' }
TODifference >> precision [
	"The same change can show in several places: a subscription is also a part of the value of a variable. The place that says the most about it has the lowest number."

	^ #( 'method' 'class' 'announcement' 'global' 'variable' 'global contents' 'variable contents' ) indexOf: kind ifAbsent: [ 8 ]
]

{ #category : 'printing' }
TODifference >> printOn: aStream [

	aStream nextPutAll: self description
]

{ #category : 'private' }
TODifference >> quote: aString from: start [

	| text |
	text := aString allButFirst: (start - 1 min: aString size).
	^ String streamContents: [ :stream |
			  stream nextPut: $".
			  start > 1 ifTrue: [ stream << '...' ].
			  stream << (text truncateWithElipsisTo: self textLimit).
			  stream nextPut: $" ]
]

{ #category : 'initialization' }
TODifference >> setKind: aString name: anotherString before: fieldsBefore after: fieldsAfter [

	kind := aString.
	name := anotherString.
	before := fieldsBefore.
	after := fieldsAfter
]

{ #category : 'private' }
TODifference >> startOfDifferenceBetween: old and: new [
	"A long value is shown from a little before its first difference."

	| index |
	(old size max: new size) <= self textLimit ifTrue: [ ^ 1 ].
	index := 1.
	[ index <= old size and: [ index <= new size and: [ (old at: index) = (new at: index) ] ] ] whileTrue: [ index := index + 1 ].
	^ index - 40 max: 1
]

{ #category : 'private' }
TODifference >> textLimit [

	^ 160
]

{ #category : 'private' }
TODifference >> textOf: anAspect from: old to: new [
	"The state holds only a hash of a comment, and the source of a method is too long for one line."

	| start |
	(#( 'comment' 'source' ) includes: anAspect) ifTrue: [ ^ 'the {1} changed' format: { anAspect } ].
	start := self startOfDifferenceBetween: old and: new.
	^ 'the {1} {2} became {3}' format: {
			  anAspect.
			  (self quote: old from: start).
			  (self quote: new from: start) }
]

{ #category : 'private' }
TODifference >> title [

	self isMethod ifTrue: [ ^ name ].
	^ (kind = 'announcement'
		   ifTrue: [ 'The subscription of {2}' ]
		   ifFalse: [ 'The {1} {2}' ]) format: {
			  (kind copyReplaceAll: ' contents' with: '').
			  name }
]

{ #category : 'private' }
TODifference >> writeChangesOn: aStream [

	| changes |
	changes := OrderedCollection new.
	self aspects withIndexDo: [ :aspect :index |
			| old new |
			old := before at: index ifAbsent: [ '' ].
			new := after at: index ifAbsent: [ '' ].
			old = new ifFalse: [ changes add: (self textOf: aspect from: old to: new) ] ].
	changes ifEmpty: [
			aStream << 'was compiled again, with the same source, time stamp and protocol'.
			^ self ].
	changes do: [ :each | aStream << each ] separatedBy: [ aStream << ', ' ]
]
