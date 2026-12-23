"
I test TORecorder, in copies of an image and in the image that runs me.
"
Class {
	#name : 'TORecorderTest',
	#superclass : 'TestCase',
	#category : 'TestOrder-Tests-Images',
	#package : 'TestOrder-Tests',
	#tag : 'Images'
}

{ #category : 'accessing' }
TORecorderTest class >> resources [

	^ { TOPlantedImage }
]

{ #category : 'accessing' }
TORecorderTest >> defaultTimeLimit [

	^ 30 minutes
]

{ #category : 'private' }
TORecorderTest >> namesIn: aRun [

	^ aRun order tests collect: [ :each | each name ] as: Array
]

{ #category : 'private' }
TORecorderTest >> recorder [

	^ TORecorder on: TOPlantedImage current replayer
]

{ #category : 'tests' }
TORecorderTest >> testCaseThatItsClassDoesNotBuild [
	"The class builds the numbers 1 to 3. A copy could not build the number 4, and must not run another one in its place."

	| case |
	case := TOPlantedParametrizedTest selector: #testNumberIsSmall.
	case parametersToUse: { (#number -> 4) asTestParameter }.
	self
		should: [
				(TORecorder on: TOThisImage new) runSuite: (TestSuite new
						 addTest: case;
						 yourself) ]
		raise: TOError
		whoseDescriptionIncludes: 'testNumberIsSmall(#number->4)'
		description: 'The error names the test'
]

{ #category : 'tests' }
TORecorderTest >> testCasesOfAParametrizedTest [
	"Each case is found again at its own place, in any order. The cases leave their number in a variable, so they run in a copy."

	| run |
	run := self recorder runSuite: TOPlantedParametrizedTest buildSuite.
	run order tests do: [ :each | self assert: (each label endsWith: ('->{1})' format: { each index })) ].
	self assert: run order size equals: 9
]

{ #category : 'tests' }
TORecorderTest >> testMissingPackage [

	| recorder order |
	recorder := self recorder.
	order := (recorder
		          runFromConsole: (TOConsoleReader on: '[unix] Beginning to run tests of TestOrder-Planted-Elsewhere with random seed 5
[unix] Beginning to run tests of No-Such-Tests with random seed 5
')
		          reports: nil) order.
	self assert: recorder missing equals: #( 'No-Such-Tests' ).
	self assert: (order suites collect: [ :each | each name ] as: Array) equals: #( 'TestOrder-Planted-Elsewhere' ).
	self assert: order suites first seed equals: 5
]

{ #category : 'tests' }
TORecorderTest >> testOrderOfReports [

	| folder recorder run |
	folder := FileSystem memory / 'reports'.
	folder ensureCreateDirectory.
	folder / 'Tests-Test.xml' writeStreamDo: [ :stream |
			stream << '<?xml version="1.0" encoding="UTF-8"?>
<testsuite name="TestOrder-Planted-Elsewhere" tests="3" timestamp="6:12:38 pm" failures="1" errors="0" time="1">
	<testcase classname="Unix64.Tests.TestOrder.Planted.Elsewhere.TOPlantedElsewhereTest" name="testReversesArrays" time="0.0"></testcase>
	<testcase classname="Unix64.Tests.TestOrder.Planted.Elsewhere.TOPlantedElsewhereTest" name="testOfAnotherVersion" time="0.0"></testcase>
	<testcase classname="Unix64.Tests.TestOrder.Planted.Elsewhere.TOPlantedElsewhereTest" name="testJoinsStrings" time="0.0"><failure type="TestFailure" message="Bad"></failure></testcase>
</testsuite>' ].
	recorder := self recorder.
	run := recorder runFromReports: (TOJUnitReader readFrom: folder).
	self
		assert: (self namesIn: run)
		equals: #( 'TOPlantedElsewhereTest>>#testReversesArrays' 'TOPlantedElsewhereTest>>#testJoinsStrings' ).
	self assert: (run failures collect: [ :each | each name ] as: Array) equals: #( 'TOPlantedElsewhereTest>>#testJoinsStrings' ).
	self assert: recorder missing equals: #( 'TOPlantedElsewhereTest>>testOfAnotherVersion' )
]

{ #category : 'tests' }
TORecorderTest >> testPackageWithoutReport [
	"The build ran both packages, and left the report of one of them. The image says how it orders the tests of the other one."

	| folder recorder run |
	folder := FileSystem memory / 'reports'.
	folder ensureCreateDirectory.
	folder / 'Tests-Test.xml' writeStreamDo: [ :stream |
			stream << '<testsuite name="TestOrder-Planted" tests="1" timestamp="6:12:38 pm">
	<testcase classname="Unix64.Tests.TestOrder.Planted.TOPlantedAloneTest" name="testAddsNumbers" time="0.0"></testcase>
</testsuite>' ].
	recorder := self recorder.
	run := recorder
		       runFromConsole: (TOConsoleReader on: '[unix] Beginning to run tests of TestOrder-Planted-Elsewhere with random seed 5
[unix] Beginning to run tests of TestOrder-Planted with random seed 5
')
		       reports: (TOJUnitReader readFrom: folder).
	self assert: (run order suites collect: [ :each | each name -> each tests size ] as: Array) equals: {
			('TestOrder-Planted-Elsewhere' -> 3).
			('TestOrder-Planted' -> 1) }.
	self assert: recorder packagesWithoutReport equals: #( 'TestOrder-Planted-Elsewhere' ).
	self assertEmpty: recorder missing.
	self assert: (run origin includesSubstring: 'TestOrder-Planted-Elsewhere')
]

{ #category : 'tests' }
TORecorderTest >> testParametersHaveTheirOwnTests [

	| names |
	names := (self recorder orderOfPackages: #( 'TestOrder-Planted' )) tests collect: [ :each | each name ] as: Array.
	self
		assertCollection: names
		includesAll:
		#( 'TOPlantedParametrizedTest>>#testLeavesNumber(#number->1)' 'TOPlantedParametrizedTest>>#testLeavesNumber(#number->2)' )
]

{ #category : 'tests' }
TORecorderTest >> testPattern [

	| recorder order |
	recorder := self recorder.
	order := recorder orderOfPackages: #( 'TestOrder-Planted.*' 'No-Such-.*' ).
	self
		assertCollection: (order suites collect: [ :each | each name ])
		hasSameElements: #( 'TestOrder-Planted' 'TestOrder-Planted-Elsewhere' ).
	self assert: recorder missing equals: #( 'No-Such-.*' )
]

{ #category : 'tests' }
TORecorderTest >> testRunOrderWithResourceAndFailure [

	| order run |
	order := TOOrder suites: { (TOPlantedImage current
			          suite: 'Planted'
			          of: #( 'TOPlantedResourceTest>>#testReadsFirstItem' 'TOPlantedAloneTest>>#testAlwaysFails' )) }.
	run := self recorder runOrder: order.
	self assert: (self namesIn: run) equals: #( 'TOPlantedResourceTest>>#testReadsFirstItem'
	   'TOPlantedAloneTest>>#testAlwaysFails' ).
	self assert: run order suites first resources asArray equals: #( 'TOPlantedResource' ).
	self assert: (run failures collect: [ :each | each name ] as: Array) equals: #( 'TOPlantedAloneTest>>#testAlwaysFails' ).
	self assert: (run resultOf: run failures first) exceptionName equals: 'TestFailure'
]

{ #category : 'tests' }
TORecorderTest >> testRunPackages [

	| run |
	run := self recorder runPackages: #( 'TestOrder-Planted-Elsewhere' ).
	self assert: (run order suites collect: [ :each | each name ] as: Array) equals: #( 'TestOrder-Planted-Elsewhere' ).
	self
		assertCollection: (self namesIn: run)
		hasSameElements: #( 'TOPlantedElsewhereTest>>#testCompilesGreeting' 'TOPlantedElsewhereTest>>#testJoinsStrings'
			   'TOPlantedElsewhereTest>>#testReversesArrays' ).
	run order tests do: [ :each | self assert: (run resultOf: each) outcome equals: 'passed' ].
	self assert: run imageVersion equals: SystemVersion current asString.
	self denyEmpty: run vmVersion
]

{ #category : 'tests' }
TORecorderTest >> testRunSuiteInThisImage [

	| run |
	run := (TORecorder on: TOThisImage new) runSuite: TOVerdictTest buildSuite.
	self
		assertCollection: (self namesIn: run)
		hasSameElements: (TOVerdictTest buildSuite tests collect: [ :each | 'TOVerdictTest>>#' , each selector ]).
	self assertEmpty: run failures.
	self assert: run imageVersion equals: SystemVersion current asString
]

{ #category : 'tests' }
TORecorderTest >> testRunThatIsStopped [
	"The tests after the one that hangs did not run, so they are not in the run."

	| replayer order run |
	replayer := TOPlantedImage current replayer.
	replayer limit: 5.
	order := TOOrder suites: { (TOPlantedImage current
			          suite: 'Planted'
			          of:
			          #( 'TOPlantedHangingTest>>#testJoinsStrings' 'TOPlantedHangingTest>>#testHangs' 'TOPlantedHangingTest>>#testIsNotReached' )) }.
	run := (TORecorder on: replayer) runOrder: order.
	self assert: (self namesIn: run) equals: #( 'TOPlantedHangingTest>>#testJoinsStrings' 'TOPlantedHangingTest>>#testHangs' ).
	self assert: (run resultOf: run order tests first) outcome equals: 'passed'.
	self assert: (run resultOf: run order victim) isNil.
	self assert: run isInterrupted.
	self assert: run interruption equals: 'the time limit was reached while TOPlantedHangingTest>>#testHangs was running'
]

{ #category : 'tests' }
TORecorderTest >> testTestThatTheImageHasNot [

	| recorder run |
	recorder := self recorder.
	run := recorder runOrder: (TOOrder suites: { (TOSuite named: 'One' tests: {
					         (TOTest named: 'TOPlantedAloneTest>>#testIsNotThere').
					         (TOTest named: 'TOPlantedAloneTest>>#testAddsNumbers') }) }).
	self assert: (self namesIn: run) equals: #( 'TOPlantedAloneTest>>#testAddsNumbers' ).
	self assert: recorder missing equals: #( 'TOPlantedAloneTest>>#testIsNotThere' ).
	self deny: run isInterrupted
]
