"
I am a planted case: a culprit that leaves a subscription to the announcements of the system.

- Victim: testNeedsNoSubscription
- Culprit: testLeavesSubscription
- The other tests change nothing.

My victim fails in some orders, and must: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedSubscriptionTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedSubscriptionTest >> testAddsNumbers [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedSubscriptionTest >> testJoinsStrings [

	self assert: 'ab' , 'c' equals: 'abc'
]

{ #category : 'tests' }
TOPlantedSubscriptionTest >> testLeavesSubscription [

	self class codeChangeAnnouncer when: ClassAdded do: [ :announcement | announcement ] for: self class.
	self assert: (self class codeChangeAnnouncer hasSubscriber: self class)
]

{ #category : 'tests' }
TOPlantedSubscriptionTest >> testNeedsNoSubscription [

	self deny: (self class codeChangeAnnouncer hasSubscriber: self class)
]
