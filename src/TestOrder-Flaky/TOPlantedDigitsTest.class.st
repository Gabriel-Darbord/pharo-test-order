"
My tests depend on the last digits of the clock. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedDigitsTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedDigitsTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedDigitsTest >> testDeep [

	| library |
	library := TOPlantedLibrary new.
	self deny: library newName equals: library newName
]

{ #category : 'tests' }
TOPlantedDigitsTest >> testDeepTwin [

	| library |
	library := TOPlantedLibrary new.
	self deny: (library newNameAfter: 1) equals: (library newNameAfter: 2)
]

{ #category : 'tests' }
TOPlantedDigitsTest >> testDurationTwin [
	"With zeros in the place of all the microseconds, both looks give the same second. No clock is so slow, so it is no answer."

	self assert: [ (Delay forMilliseconds: 50) wait ] millisecondsToRun > 20
]

{ #category : 'tests' }
TOPlantedDigitsTest >> testNear [
	"On Windows the clock goes on by a thousand microseconds at once, so this fails there once in a thousand times. Elsewhere it is much rarer."

	self assert: Time microsecondClockValue \\ 1000000 > 0
]

{ #category : 'tests' }
TOPlantedDigitsTest >> testNearTwin [

	self assert: (Time microsecondClockValue \\ 1000000 between: 0 and: 999999)
]
