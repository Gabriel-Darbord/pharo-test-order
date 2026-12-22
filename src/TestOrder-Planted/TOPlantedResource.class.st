"
I am the resource that the tests of TOPlantedResourceTest share. I hold one item when I am new.
"
Class {
	#name : 'TOPlantedResource',
	#superclass : 'TestResource',
	#instVars : [
		'items'
	],
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'accessing' }
TOPlantedResource >> items [

	^ items
]

{ #category : 'running' }
TOPlantedResource >> setUp [

	super setUp.
	items := OrderedCollection with: 'first'
]
