"
My tests depend on the start of a new day. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedMidnightTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedMidnightTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedMidnightTest >> testDeep [

	self assert: TOPlantedLibrary new secondsUntilTomorrow <= 86400
]

{ #category : 'tests' }
TOPlantedMidnightTest >> testDeepTwin [

	self assert: (TOPlantedLibrary new secondsUntilDayAfter: DateAndTime now) <= 86400
]

{ #category : 'tests' }
TOPlantedMidnightTest >> testDurationTwin [
	"The change for midnight adds a part of a second, and that alone makes this fail. It is no answer."

	self assert: [ TOPlantedLibrary new secondsUntilTomorrow ] millisecondsToRun < 700
]

{ #category : 'tests' }
TOPlantedMidnightTest >> testNear [

	self assert: Date today equals: Date today
]

{ #category : 'tests' }
TOPlantedMidnightTest >> testNearTwin [

	| today |
	today := Date today.
	self assert: Date today >= today
]
