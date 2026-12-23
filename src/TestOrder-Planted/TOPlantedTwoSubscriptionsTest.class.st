"
I am a planted case: a culprit that leaves two subscriptions to the announcements of the system, of which only one matters to a victim.

- Victims: testNeedsNoSubscriptionToAdditions and testNeedsNoSubscriptionToRemovals
- Culprit of both: testLeavesTwoSubscriptions
- What decides: the subscription to ClassAdded for the first victim, and the one to ClassRemoved for the second. The other subscription does not decide.
- testAddsNumbers changes nothing.

My victims fail in some orders, and must: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedTwoSubscriptionsTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'private' }
TOPlantedTwoSubscriptionsTest >> subscriptionsTo: anAnnouncementClass [

	^ self class codeChangeAnnouncer subscriptions subscriptions select: [ :each |
		  each subscriber == self class and: [ each announcementClass = anAnnouncementClass ] ]
]

{ #category : 'tests' }
TOPlantedTwoSubscriptionsTest >> testAddsNumbers [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedTwoSubscriptionsTest >> testLeavesTwoSubscriptions [

	{
		ClassAdded.
		ClassRemoved } do: [ :each | self class codeChangeAnnouncer when: each do: [ :announcement | announcement ] for: self class ].
	self assert: (self class codeChangeAnnouncer hasSubscriber: self class)
]

{ #category : 'tests' }
TOPlantedTwoSubscriptionsTest >> testNeedsNoSubscriptionToAdditions [

	self assertEmpty: (self subscriptionsTo: ClassAdded)
]

{ #category : 'tests' }
TOPlantedTwoSubscriptionsTest >> testNeedsNoSubscriptionToRemovals [

	self assertEmpty: (self subscriptionsTo: ClassRemoved)
]
