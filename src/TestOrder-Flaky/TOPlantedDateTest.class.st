"
My tests depend on the date. `testNear` does it in the test itself, `testDeep` in the code that it runs. Their twins, `testNearTwin` and `testDeepTwin`, use the same thing and do not depend on it.

	TOCauseSearch test: (TOTest named: 'TOPlantedDateTest>>#testNear') replayer: aReplayer

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedDateTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'tests' }
TOPlantedDateTest >> testDeep [

	| today |
	today := Date today.
	self assert: (TOPlantedLibrary new dayAfter: today) > today
]

{ #category : 'tests' }
TOPlantedDateTest >> testDeepTwin [

	| today |
	today := Date today.
	self assert: (TOPlantedLibrary new nextDayAfter: today) > today
]

{ #category : 'tests' }
TOPlantedDateTest >> testNear [
	"The next year has not each day of a leap year."

	| today |
	today := Date today.
	self assert: (Date year: today year + 1 month: today monthIndex day: today dayOfMonth) > today
]

{ #category : 'tests' }
TOPlantedDateTest >> testNearTwin [

	| today |
	today := Date today.
	self assert: (today addMonths: 12) > today
]
