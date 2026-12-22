"
I am a planted case: a run that hangs before it comes to the victim.

- Victim: testIsNotReached
- testHangs never ends. It runs above the process that watches the time limit of the tests, so SUnit cannot stop it.
- The right answer is that the run broke, in testHangs.

Do not run me in an image that you need: testHangs takes it away from you.
"
Class {
	#name : 'TOPlantedHangingTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedHangingTest >> testHangs [

	[ [ true ] whileTrue ] forkAt: Processor timingPriority - 1.
	self fail: 'The loop above has the whole image'
]

{ #category : 'tests' }
TOPlantedHangingTest >> testIsNotReached [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedHangingTest >> testJoinsStrings [

	self assert: 'ab' , 'c' equals: 'abc'
]
