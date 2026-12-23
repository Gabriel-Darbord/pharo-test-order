"
I am a planted case: a victim whose method is compiled again by an earlier test, with other values and the same size.

- Victim: testComparesTwoTexts, which alone fails at `self assert: 'a' equals: 'b'`
- After testCompilesTheVictim, the victim fails at `self assert: 'x' equals: 'y'`, which is at the same place in a method of the same size.
- So a tool that reads the first text after the run says something wrong. The right answer for a run that was stopped is that the statement is not known.

My victim fails, and must: I show what TestOrder finds. Do not repair me.

"
Class {
	#name : 'TOPlantedRecompiledTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedRecompiledTest >> testComparesTwoTexts [

	self assert: 'a' equals: 'b'
]

{ #category : 'tests' }
TOPlantedRecompiledTest >> testCompilesTheVictim [

	self class
		compile: 'testComparesTwoTexts

	self assert: ''x'' equals: ''y'''
		classified: 'tests'.
	self assert: (self class >> #testComparesTwoTexts hasLiteral: 'x')
]
