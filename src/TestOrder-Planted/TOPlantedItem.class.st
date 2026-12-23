"
I am a part of a planted case: an object that knows the registry which holds it. All my instances print the same text. See TOPlantedRegisteredTest.

	registry := OrderedCollection new.
	registry add: (TOPlantedItem in: registry number: 1)

"
Class {
	#name : 'TOPlantedItem',
	#superclass : 'Object',
	#instVars : [
		'registry',
		'number'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'instance creation' }
TOPlantedItem class >> in: aCollection number: anInteger [

	^ self new
		  setRegistry: aCollection number: anInteger;
		  yourself
]

{ #category : 'accessing' }
TOPlantedItem >> number [

	^ number
]

{ #category : 'accessing' }
TOPlantedItem >> registry [

	^ registry
]

{ #category : 'initialization' }
TOPlantedItem >> setRegistry: aCollection number: anInteger [

	registry := aCollection.
	number := anInteger
]
