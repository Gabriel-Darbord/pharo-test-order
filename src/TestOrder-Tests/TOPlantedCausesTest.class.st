"
I shake the planted tests of `TestOrder-Flaky`, one class for each kind of change, in copies of an image.

In each class, `testNear` and `testDeep` depend on one thing around them, and `testNearTwin` and `testDeepTwin` use the same thing correctly. The tool must name this thing for the first two, with code that shows it in a stock image, and must say nothing about the twins.
"
Class {
	#name : 'TOPlantedCausesTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Tests-Images',
	#package : 'TestOrder-Tests',
	#tag : 'Images'
}

{ #category : 'accessing' }
TOPlantedCausesTest class >> resources [

	^ { TOPlantedImage }
]

{ #category : 'tests' }
TOPlantedCausesTest >> assert: aClass dependsOn: aChangeClass [

	| shake |
	shake := self shake: aClass.
	self assertEmpty: shake failing.
	self assertEmpty: shake broken.
	self assertEmpty: shake skipped.
	self assertEmpty: (shake chance collect: [ :each | each victim name ]).
	self
		assert: (shake findings collect: [ :each | each victim selector asString ] as: Array) sorted
		equals: #( 'testDeep' 'testNear' ).
	shake findings do: [ :search |
			| cause |
			cause := search causes first.
			self assert: cause change class identicalTo: aChangeClass.
			self assert: (search snippetDecides: cause) ]
]

{ #category : 'tests' }
TOPlantedCausesTest >> defaultTimeLimit [

	^ 30 minutes
]

{ #category : 'tests' }
TOPlantedCausesTest >> shake: aClass [

	^ (TOShake on: TOPlantedImage current replayer)
		  repeats: 3;
		  shake: (TOOrder suites:
					   { (TOSuite
						    named: aClass name
						    tests: (aClass selectors sorted collect: [ :each | TOTest className: aClass name selector: each ])) });
		  yourself
]

{ #category : 'tests' }
TOPlantedCausesTest >> testCollector [

	self assert: TOPlantedCollectorTest dependsOn: TOCollectorChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testDate [

	self assert: TOPlantedDateTest dependsOn: TODateChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testDigits [

	self assert: TOPlantedDigitsTest dependsOn: TOClockDigitsChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testFile [

	self assert: TOPlantedFileTest dependsOn: TOSharedFileChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testFolder [

	self assert: TOPlantedFolderTest dependsOn: TOFolderOrderChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testHash [

	self assert: TOPlantedHashTest dependsOn: TOHashChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testMidnight [

	self assert: TOPlantedMidnightTest dependsOn: TOMidnightChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testNetwork [

	self assert: TOPlantedNetworkTest dependsOn: TONetworkChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testPause [

	self assert: TOPlantedPauseTest dependsOn: TOPauseChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testPort [

	self assert: TOPlantedPortTest dependsOn: TOPortChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testSecond [

	self assert: TOPlantedSecondTest dependsOn: TONextSecondChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testSeed [

	self assert: TOPlantedSeedTest dependsOn: TOSeedChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testVariable [

	self assert: TOPlantedVariableTest dependsOn: TOVariableChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testZone [

	self assert: TOPlantedZoneTest dependsOn: TOTimeZoneChange
]
