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

{ #category : 'private' }
TOPlantedCausesTest >> assert: aClass dependsOn: aChangeClass [

	| shake |
	shake := self shake: aClass.
	self assertEmpty: shake failing.
	self assertEmpty: shake broken.
	self assertEmpty: shake skipped.
	self assertEmpty: (shake chance collect: [ :each | self textOfSearch: each ]).
	self
		assert: (shake findings collect: [ :each | each victim selector asString ] as: Array) sorted
		equals: #( 'testDeep' 'testNear' ).
	shake findings do: [ :search |
			search causes do: [ :cause |
					self assert: cause change class identicalTo: aChangeClass.
					self assert: (search snippetDecides: cause) ] ]
]

{ #category : 'private' }
TOPlantedCausesTest >> assertSearchOf: aClass finds: aKind [
	"Some tests fail without a change too, always or now and then, so TOShake leaves them out or has no certain end. The whole search has."

	| searches |
	searches := #( testNear testDeep testNearTwin testDeepTwin ) collect: [ :each |
			            | search |
			            search := TOCauseSearch
				                      test: (TOTest className: aClass name selector: each)
				                      replayer: TOPlantedImage current replayer.
			            search
				            repeats: 5;
				            search.
			            search ].
	self assert: (searches collect: [ :each | each causes collect: [ :cause | cause change kind ] as: Array ]) equals: {
			{ aKind }.
			{ aKind }.
			#(  ).
			#(  ) }
]

{ #category : 'tests' }
TOPlantedCausesTest >> defaultTimeLimit [

	^ 30 minutes
]

{ #category : 'tests' }
TOPlantedCausesTest >> shake: aClass [

	^ (TOShake on: TOPlantedImage current replayer)
		  repeats: 3;
		  searchesEach: true;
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
TOPlantedCausesTest >> testFileClock [

	self assert: TOPlantedFileClockTest dependsOn: TOFileClockChange
]

{ #category : 'tests' }
TOPlantedCausesTest >> testFolder [
	"Windows and macOS sort the names, and these pass. Linux does not, and there they can fail each time without a change."

	self assertSearchOf: TOPlantedFolderTest finds: 'folder'
]

{ #category : 'tests' }
TOPlantedCausesTest >> testHash [
	"These fail every other time without a change."

	self assertSearchOf: TOPlantedHashTest finds: 'hash'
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

{ #category : 'private' }
TOPlantedCausesTest >> textOfSearch: aSearch [
	"Say what a test did under the changes, when it should not have failed."

	^ String streamContents: [ :text |
			  text << aSearch victim name.
			  aSearch trials do: [ :trial |
					  trial hits , (trial broken collect: [ :each | each -> 'broken' ]) do: [ :each |
						  text << '; ' << each key printString << ': ' << each value printString ] ] ]
]
