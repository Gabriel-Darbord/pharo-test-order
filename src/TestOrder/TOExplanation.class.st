"
I say what one culprit left changed in the image, and which of these changes makes the victim fail.

`differences` are all the changes that TOExplainer saw. `deciding` are the ones that decide: when only these are undone, right before the victim, the victim passes. `undone` is the tally of the replays that checked it. When `deciding` is empty, no change that I can undo decides, and the reason is in something else, such as an object that no variable holds, a file, or a part of a value that TOImageScript does not read.
"
Class {
	#name : 'TOExplanation',
	#superclass : 'Object',
	#instVars : [
		'culprit',
		'differences',
		'deciding',
		'undone'
	],
	#category : 'TestOrder-Explain',
	#package : 'TestOrder',
	#tag : 'Explain'
}

{ #category : 'instance creation' }
TOExplanation class >> culprit: aTest differences: aCollection deciding: someDifferences undone: aTally [

	^ self new
		  setCulprit: aTest
		  differences: aCollection
		  deciding: someDifferences
		  undone: aTally
]

{ #category : 'accessing' }
TOExplanation >> culprit [

	^ culprit
]

{ #category : 'accessing' }
TOExplanation >> deciding [

	^ deciding
]

{ #category : 'accessing' }
TOExplanation >> differences [

	^ differences
]

{ #category : 'testing' }
TOExplanation >> isDecided [

	^ deciding isNotEmpty
]

{ #category : 'printing' }
TOExplanation >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << culprit name << ': '.
	deciding do: [ :each | aStream << each description ] separatedBy: [ aStream << '; ' ].
	aStream << ')'
]

{ #category : 'initialization' }
TOExplanation >> setCulprit: aTest differences: aCollection deciding: someDifferences undone: aTally [

	culprit := aTest.
	differences := aCollection.
	deciding := someDifferences.
	undone := aTally
]

{ #category : 'accessing' }
TOExplanation >> undone [

	^ undone
]
