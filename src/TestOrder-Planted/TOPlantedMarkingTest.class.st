"
I have the culprit of a planted case, in a class that does not use the resource of the victim. See TOPlantedCleanedTest.

"
Class {
	#name : 'TOPlantedMarkingTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'tests' }
TOPlantedMarkingTest >> testLeavesMark [

	   TOPlantedCleanedTest mark: 'left by a test'.
	   self assert: TOPlantedCleanedTest mark isNotNil
]
