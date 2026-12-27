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

{ #category : 'private' }
TORecorderTest >> assert: aRun has: outcomes builds: numbers [

	self assert: (aRun order tests collect: [ :each | (aRun resultOf: each) outcome ] as: Array) equals: outcomes.
	self assert: (aRun order tests collect: [ :each | each build ] as: Array) equals: numbers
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
TORecorderTest >> record: cases [

	^ self recorder runSuite: (TestSuite new
			   addTests: cases;
			   yourself)
]

{ #category : 'private' }
TORecorderTest >> recorder [

	^ TORecorder on: TOPlantedImage current replayer
]

{ #category : 'private' }
TORecorderTest >> reportsOf: names [
	"Answer a reader of a report for each of these planted packages, with one test in each."

	| folder tests |
	folder := FileSystem memory / 'reports'.
	folder ensureCreateDirectory.
	tests := Dictionary new
		         at: 'TestOrder-Planted' put: 'TOPlantedAloneTest';
		         at: 'TestOrder-Planted-Elsewhere' put: 'TOPlantedElsewhereTest';
		         yourself.
	names do: [ :each |
			folder / (each , '.xml') writeStreamDo: [ :stream |
					stream << ('<testsuite name="{1}" tests="1" timestamp="6:12:38 pm" seed="5">
	<testcase classname="Unix64.Tests.{2}" name="testJoinsStrings" time="0.0"></testcase>
</testsuite>' format: {
							 each.
							 (tests at: each) }) ] ].
	^ TOJUnitReader readFrom: folder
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
TORecorderTest >> testCaseWithTheNameOfAnotherOne [
	"The class builds no case with two signals, and the name does not tell."

	| case semaphore |
	semaphore := Semaphore new
		             signal;
		             signal;
		             yourself.
	case := TOPlantedSemaphoreTest selector: #testHasNoSignal.
	case parametersToUse: { (#semaphore -> semaphore) asTestParameter }.
	self
		should: [
				(TORecorder on: TOThisImage new) runSuite: (TestSuite new
						 addTest: case;
						 yourself) ]
		raise: TOError
		whoseDescriptionIncludes: 'testHasNoSignal'
		description: 'The error names the test'
]

{ #category : 'tests' }
TORecorderTest >> testCasesInOneRegistry [
	"The registry of the class holds the parameters of all the suites, and each parameter holds the registry. Only the second case fails. A suite shuffles its tests, so their order is not known."

	| cases run tests |
	cases := TOPlantedRegisteredTest buildSuite tests.
	self assert: cases first nameForReport equals: cases second nameForReport.
	run := self record: {
			       cases second.
			       cases first.
			       cases second }.
	tests := run order tests.
	self assert: (tests collect: [ :each | each index ] as: Array) sorted equals: #( 1 2 2 ).
	tests do: [ :each |
			self assert: each build equals: 1.
			self assert: (run resultOf: each) outcome equals: (#( 'passed' 'failed' ) at: each index) ].
	run := self recorder runSuite: TOPlantedRegisteredTest buildSuite.
	self assert: (run failures collect: [ :each | each index ] as: Array) equals: #( 2 )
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
TORecorderTest >> testCasesThatHoldAlikeObjects [
	"One pair holds an object twice, and the other one holds two. The names are the same."

	| cases run |
	cases := TOPlantedPairTest buildSuite tests.
	self assert: cases first nameForReport equals: cases second nameForReport.
	#( 1 'passed' 2 'failed' ) pairsDo: [ :index :outcome |
			run := self record: { (cases at: index) }.
			self assert: run order victim index equals: index.
			self assert: (run resultOf: run order victim) outcome equals: outcome ]
]

{ #category : 'tests' }
TORecorderTest >> testCasesWithTheSameName [
	"Both cases have the name testHasNoSignal(#semaphore->a Semaphore()), and only the second one fails. A suite shuffles its tests, so their order is not known."

	| cases suite run |
	cases := TOPlantedSemaphoreTest buildSuite tests.
	#( #( 1 ) #( 2 ) #( 2 1 ) ) do: [ :numbers |
			suite := TestSuite new.
			numbers do: [ :each | suite addTest: (cases at: each) ].
			run := self recorder runSuite: suite.
			self assertCollection: (run order tests collect: [ :each | each index ]) hasSameElements: numbers.
			self assert: (run failures collect: [ :each | each index ] as: Array) equals: (numbers copyWithout: 1) ]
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
TORecorderTest >> testNamed [
	"Only the image knows the place of a test with parameters. A name without them needs no image."

	| test |
	test := self recorder testNamed: 'TOPlantedParametrizedTest>>#testLeavesNumber(#number->2)'.
	self assert: test index equals: 2.
	self assert: test selector equals: 'testLeavesNumber'.
	self assert: test name equals: 'TOPlantedParametrizedTest>>#testLeavesNumber(#number->2)'.
	self assert: ((TORecorder on: nil) testNamed: 'A>>testOne') name equals: 'A>>#testOne'.
	#( 'TOPlantedParametrizedTest>>#testLeavesNumber(#number->4)' 'NoSuchTest>>#testOne(#number->1)' ) do: [ :each |
			self
				should: [ self recorder testNamed: each ]
				raise: TOError
				whoseDescriptionIncludes: 'The image has no test'
				description: 'The error names the test' ]
]

{ #category : 'tests' }
TORecorderTest >> testOneInstanceTwice [

	self
		assert: (self record: (Array new: 2 withAll: (TOPlantedInstanceTest selector: #testIsAnotherInstance)))
		has: #( 'passed' 'failed' )
		builds: #( 1 1 )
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
TORecorderTest >> testPackageThatRunsTwice [
	"The order of the console stays, whether all the packages have a report, some of them or none."

	| console |
	console := TOConsoleReader on: '[unix] Beginning to run tests of TestOrder-Planted with random seed 5
[unix] Beginning to run tests of TestOrder-Planted-Elsewhere with random seed 5
[unix] Beginning to run tests of TestOrder-Planted with random seed 5
'.
	{
		(self reportsOf: #( 'TestOrder-Planted' 'TestOrder-Planted-Elsewhere' )).
		(self reportsOf: #( 'TestOrder-Planted-Elsewhere' )).
		(self reportsOf: #( 'TestOrder-Planted' )).
		nil } do: [ :reports |
			| order |
			order := (self recorder runFromConsole: console reports: reports) order.
			self
				assert: (order suites collect: [ :each | each name ] as: Array)
				equals: #( 'TestOrder-Planted' 'TestOrder-Planted-Elsewhere' 'TestOrder-Planted' ).
			self assert: order tests asIdentitySet size equals: order size ]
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
TORecorderTest >> testRunThatIsStoppedAfterAMethodChanged [
	"The method that failed is not the one that a fresh copy has, so its statement is not known. The text of the failure was written during the run."

	| names replayer whole stopped result |
	names := #( 'TOPlantedRecompiledTest>>#testCompilesTheVictim' 'TOPlantedRecompiledTest>>#testComparesTwoTexts' ).
	whole := self recorder runOrder: (TOOrder suites: { (TOPlantedImage current suite: 'Planted' of: names) }).
	self assert: ((whole resultOf: whole failures first) assertion endsWith: ': self assert: ''x'' equals: ''y''').
	replayer := TOPlantedImage current replayer.
	replayer limit: 5.
	stopped := (TORecorder on: replayer) runOrder:
		           (TOOrder suites:
			            { (TOPlantedImage current suite: 'Planted' of: (names copyWith: 'TOPlantedHangingTest>>#testHangs')) }).
	self assert: stopped isInterrupted.
	self assert: stopped failures size equals: 1.
	result := stopped resultOf: stopped failures first.
	self assert: result assertion equals: ''.
	self assert: result messageText equals: (whole resultOf: whole failures first) messageText.
	self assert: ((whole resultOf: whole failures first) isSameFailureAs: result)
]

{ #category : 'tests' }
TORecorderTest >> testRunThatIsStoppedKeepsTheFailures [
	"How a test failed is written when the run ends. Here it does not end, and the run must hold the same as one that does."

	| names replayer whole stopped |
	names := #( 'TOPlantedTwiceTest>>#testLeavesMark' 'TOPlantedTwiceTest>>#testChecksTwice' 'TOPlantedAloneTest>>#testFailsInABlock' ).
	whole := self recorder runOrder: (TOOrder suites: { (TOPlantedImage current suite: 'Planted' of: names) }).
	replayer := TOPlantedImage current replayer.
	replayer limit: 5.
	stopped := (TORecorder on: replayer) runOrder:
		           (TOOrder suites:
			            { (TOPlantedImage current suite: 'Planted' of: (names copyWith: 'TOPlantedHangingTest>>#testHangs')) }).
	self assert: stopped isInterrupted.
	self assert: whole failures size equals: 2.
	self assert: stopped failures size equals: 2.
	whole failures with: stopped failures do: [ :one :other |
			self assert: (whole resultOf: one) hasDetails.
			self assert: (stopped resultOf: other) printString equals: (whole resultOf: one) printString ].
	self
		assert: (stopped resultOf: stopped failures first) assertion
		equals: 'TOPlantedTwiceTest>>#testChecksTwice: self assert: right (number 2 of 2)'
]

{ #category : 'tests' }
TORecorderTest >> testRunThatIsStoppedWithOneTestTwice [
	"The same object is at both ends of the order, and only its first place was reached."

	| replayer suite test run |
	replayer := TOPlantedImage current replayer.
	replayer limit: 5.
	suite := TOPlantedImage current
		         suite: 'Planted'
		         of: #( 'TOPlantedHangingTest>>#testJoinsStrings' 'TOPlantedHangingTest>>#testHangs' ).
	test := suite tests first.
	run := (TORecorder on: replayer) runOrder: (TOOrder suites: { (suite withTests: (suite tests copyWith: test)) }).
	self assert: (self namesIn: run) equals: #( 'TOPlantedHangingTest>>#testJoinsStrings' 'TOPlantedHangingTest>>#testHangs' )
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

{ #category : 'tests' }
TORecorderTest >> testTwoInstancesOfATest [

	self
		assert: (self record: {
					 (TOPlantedInstanceTest selector: #testIsAnotherInstance).
					 (TOPlantedInstanceTest selector: #testIsAnotherInstance) })
		has: #( 'passed' 'passed' )
		builds: #( 1 2 )
]
