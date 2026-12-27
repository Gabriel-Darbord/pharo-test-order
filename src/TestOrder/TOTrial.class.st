"
I am what one kind of change did to a test: which changes were tried, and with which of them the test ended in another way than without them.

	(TOTrial changes: (TODateChange candidatesFrom: aSight)) hits

A TOCauseSearch fills me.
"
Class {
	#name : 'TOTrial',
	#superclass : 'Object',
	#instVars : [
		'changes',
		'hits',
		'broken',
		'disturbing',
		'failing',
		'others',
		'cause'
	],
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'instance creation' }
TOTrial class >> changes: aCollection [

	^ self new setChanges: aCollection
]

{ #category : 'adding' }
TOTrial >> addChanges: aCollection [

	changes := changes , aCollection asArray
]

{ #category : 'accessing' }
TOTrial >> broken [
	"Answer the changes with which the run did not come to its end."

	^ broken
]

{ #category : 'accessing' }
TOTrial >> cause [
	"Answer the TOCause that this kind of change led to, or nil."

	^ cause
]

{ #category : 'accessing' }
TOTrial >> cause: aCause [

	cause := aCause
]

{ #category : 'accessing' }
TOTrial >> changeClass [

	^ changes first class
]

{ #category : 'accessing' }
TOTrial >> changeTitle [

	^ changes first title
]

{ #category : 'accessing' }
TOTrial >> changes [

	^ changes
]

{ #category : 'accessing' }
TOTrial >> disturbing [
	"Answer the changes that are no answer, because their control gave the same failure: see TOChange>>control."

	^ disturbing
]

{ #category : 'accessing' }
TOTrial >> failing [
	"Answer the changes with which a test that fails without them still failed, each with its result."

	^ failing
]

{ #category : 'accessing' }
TOTrial >> hits [
	"Answer the changes with which the test ended in another way than without them, each with its verdict."

	^ hits
]

{ #category : 'accessing' }
TOTrial >> others [
	"Answer the other ways in which the test ended under changes of this kind. I did not look at them after I had a cause."

	^ others
]

{ #category : 'accessing' }
TOTrial >> setChanges: aCollection [

	changes := aCollection asArray.
	hits := OrderedCollection new.
	broken := OrderedCollection new.
	disturbing := OrderedCollection new.
	failing := OrderedCollection new.
	others := OrderedCollection new
]
