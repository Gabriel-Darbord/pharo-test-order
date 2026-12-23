"
I am the resource of a planted case. I clean the mark of TOPlantedCleanedTest when I become available. See there.

"
Class {
	#name : 'TOPlantedCleaningResource',
	#superclass : 'TestResource',
	#category : 'TestOrder-Planted',
	#package : 'TestOrder-Planted'
}

{ #category : 'running' }
TOPlantedCleaningResource >> setUp [

	   super setUp.
	   TOPlantedCleanedTest mark: nil
]
