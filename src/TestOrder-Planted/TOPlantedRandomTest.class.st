"
I am a planted case: a victim that fails at random, one time in two.

- Victim: testIsLucky
- Culprit: none. The right answer is that the result is not stable.

My victim must fail now and then: I show what TestOrder finds. Do not repair me.
"
Class {
	#name : 'TOPlantedRandomTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedRandomTest >> testAddsNumbers [

	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
TOPlantedRandomTest >> testIsLucky [
	"A new generator takes its seed from the clock. The shared one of the image would give the same number in each copy."

	self assert: Random new next < 0.5
]

{ #category : 'tests' }
TOPlantedRandomTest >> testJoinsStrings [

	self assert: 'ab' , 'c' equals: 'abc'
]
