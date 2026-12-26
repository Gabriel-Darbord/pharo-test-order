"
My tests depend on the time zone. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedZoneTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedZoneTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedZoneTest >> testDeep [

	self assert: (TOPlantedLibrary new dayOfUnixTime: 43200) equals: '1 January 1970'
]

{ #category : 'tests' }
TOPlantedZoneTest >> testDeepTwin [

	self assert: (TOPlantedLibrary new minutesIn: (DateAndTime fromUnixTime: 43200) asLocal) equals: 720
]

{ #category : 'tests' }
TOPlantedZoneTest >> testNear [

	self assert: (DateAndTime fromUnixTime: 43200) asLocal dayOfMonth equals: 1
]

{ #category : 'tests' }
TOPlantedZoneTest >> testNearTwin [

	self assert: (DateAndTime fromUnixTime: 43200) asLocal asUTC dayOfMonth equals: 1
]
