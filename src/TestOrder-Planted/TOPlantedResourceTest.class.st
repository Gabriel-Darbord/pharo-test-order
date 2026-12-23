"
I am a planted case: a culprit that changes a shared resource.

- Victim: testNeedsOneItem
- Culprit: testAddsItem, which adds an item to TOPlantedResource and leaves it there
- The other tests change nothing.

The resource is made new for each suite, so the culprit and the victim must be in the same one.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedResourceTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'accessing' }
TOPlantedResourceTest class >> resources [

	^ { TOPlantedResource }
]

{ #category : 'tests' }
TOPlantedResourceTest >> testAddsItem [

	TOPlantedResource current items add: 'second'
]

{ #category : 'tests' }
TOPlantedResourceTest >> testAddsNumbers [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedResourceTest >> testNeedsOneItem [

	self assert: TOPlantedResource current items size equals: 1
]

{ #category : 'tests' }
TOPlantedResourceTest >> testReadsFirstItem [

	self assert: TOPlantedResource current items first equals: 'first'
]
