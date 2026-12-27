"
I make a run: from packages, a suite or an order that I run, or from what a build of a CI left.

	(TORecorder on: (TOReplayer image: 'Pharo.image' asFileReference)) runPackages: #( 'Collections-Tests' ).
	(TORecorder on: TOThisImage new) runSuite: SetTest buildSuite.
	(TORecorder on: aReplayer) runFromConsole: aConsoleReader reports: aJUnitReader

I ask the image for the order in which its own command line runs the tests, because this order is not the same in all versions of Pharo. With the reports of a build, the order is the one of the reports. A build can lose a report: `packagesWithoutReport` answers the names of these packages, and the image gives the order of their tests.

`missing` answers the names of the packages and the tests that the run had and the image has not: a build may run other code than the image.

A copy of the image asks the class of a test to build it again. So for each test of a suite I look for the one that its class builds and that holds the same: see TOComparison. When there is none, I signal an error and run nothing. A suite can hold two instances of one test. Then the class builds its suite twice, so that a copy has two instances too. When a suite holds one instance twice, a copy runs one instance twice.

A run that is stopped keeps the tests that began, and their failures. I ask another copy of the image for the text of the statements that failed.

"
Class {
	#name : 'TORecorder',
	#superclass : 'Object',
	#instVars : [
		'runner',
		'missing',
		'seed',
		'deprecationsAsErrors',
		'listed',
		'packagesWithoutReport',
		'spares'
	],
	#category : 'TestOrder-Record',
	#package : 'TestOrder',
	#tag : 'Record'
}

{ #category : 'instance creation' }
TORecorder class >> on: aRunner [

	^ self new
		  runner: aRunner;
		  yourself
]

{ #category : 'private' }
TORecorder >> casesLike: aTestCase in: cases [

	^ cases
		  at: ('>>' join: {
					   aTestCase class name.
					   aTestCase selector })
		  ifAbsent: [ #(  ) ]
]

{ #category : 'private' }
TORecorder >> casesOf: aTestSuite [
	"Ask the suite for the order in which it runs its tests."

	^ aTestSuite shuffledTests flatCollect: [ :each |
			  (each isKindOf: TestSuite)
				  ifTrue: [ self casesOf: each ]
				  ifFalse: [ { each } ] ]
]

{ #category : 'accessing' }
TORecorder >> deprecationsAsErrors: aBoolean [

	deprecationsAsErrors := aBoolean
]

{ #category : 'initialization' }
TORecorder >> initialize [

	super initialize.
	missing := OrderedCollection new.
	packagesWithoutReport := #(  ).
	deprecationsAsErrors := false
]

{ #category : 'private' }
TORecorder >> linesOfPackages: names [

	^ (names collect: [ :each |
			   {
				   'package'.
				   each } ]) , self seedLines
]

{ #category : 'private' }
TORecorder >> linesOfReports: names in: aJUnitReader [

	^ names flatCollect: [ :name |
			  { {
				  'suite'.
				  name } } , ((aJUnitReader testsOf: name) collect: [ :each |
					   {
						   'case'.
						   each first.
						   each second } ]) ]
]

{ #category : 'accessing' }
TORecorder >> missing [

	^ missing asArray
]

{ #category : 'private' }
TORecorder >> orderOf: suites as: names [
	"Answer the suites in the order of these names. A name without a suite is the one of a package that the image has not. When a package ran twice, the report of the last time took the place of the first one. So the suite with the results is the last one, and the others are copies without results."

	| known done last |
	known := Dictionary new.
	suites do: [ :each | known at: each name put: each ].
	done := Set new.
	last := names reversed select: [ :each | known includesKey: each ] thenCollect: [ :each |
			        | suite |
			        suite := known at: each.
			        (done includes: each)
				        ifTrue: [ suite withTests: (suite tests collect: [ :test | test copy ]) ]
				        ifFalse: [
						        done add: each.
						        suite ] ].
	^ TOOrder suites: last reversed
]

{ #category : 'recording' }
TORecorder >> orderOfPackages: names [

	^ (self runListedBy: (names asArray collect: [ :each |
				    {
					    'pattern'.
					    each } ]) , self seedLines) order
]

{ #category : 'private' }
TORecorder >> originOfReportsWithSeed: aSeed [

	^ String streamContents: [ :stream |
			  stream << 'the reports of a build, '.
			  aSeed ifNil: [ stream << 'in the order of their times' ] ifNotNil: [ stream << 'with the seed ' << aSeed asString ].
			  packagesWithoutReport ifNotEmpty: [ :names |
				  stream << '. There is no report of ' << (', ' join: names) << ', so the image gave the order of their tests' ] ]
]

{ #category : 'accessing' }
TORecorder >> packagesWithoutReport [
	"Answer the packages that a console names and of which there is no JUnit report."

	^ packagesWithoutReport
]

{ #category : 'private' }
TORecorder >> placeOf: aTestCase among: cases suchThat: aBlock [
	"Answer the place of the test among those that its class built for the same selector, or nil. A copy can only run what the class builds, so another test must not be recorded in the place of this one. The name does not tell: two parameters can print the same text."

	cases withIndexDo: [ :each :index |
		(each nameForReport = aTestCase nameForReport and: [ aBlock value: each value: index ]) ifTrue: [ ^ index ] ].
	^ nil
]

{ #category : 'private' }
TORecorder >> readFailuresOf: aLog [
	"A run that is stopped has no time to tell which statements failed. A fresh image says it from their places. The run counts more than these texts, so it stays when they cannot be read."

	aLog failuresWithoutText ifNotEmpty: [ :request |
			[ aLog readTexts: (runner textsOfFailures: request) ]
				on: TOError
				do: [ :error | error return ] ]
]

{ #category : 'recording' }
TORecorder >> runFromConsole: aConsoleReader reports: aJUnitReader [
	"Without reports, the order of the tests inside a package is the one that the image gives."

	^ self runFromPackages: aConsoleReader packages seed: aConsoleReader seed reports: aJUnitReader
]

{ #category : 'private' }
TORecorder >> runFromPackages: names seed: aSeed [

	| run |
	run := self runListedBy: (self linesOfPackages: names asOrderedCollection removeDuplicates).
	^ run
		  order: (self orderOf: run order suites as: names);
		  origin: 'the packages of a console, with the seed ' , aSeed asString;
		  yourself
]

{ #category : 'private' }
TORecorder >> runFromPackages: names seed: aSeed reports: aJUnitReader [

	| once reported others run |
	seed := aSeed.
	aJUnitReader ifNil: [ ^ self runFromPackages: names seed: aSeed ].
	once := names asOrderedCollection removeDuplicates asArray.
	reported := once select: [ :each | aJUnitReader hasReportOf: each ].
	packagesWithoutReport := once copyWithoutAll: reported.
	others := packagesWithoutReport
		          ifEmpty: [ #(  ) ]
		          ifNotEmpty: [ (self runListedBy: (self linesOfPackages: packagesWithoutReport)) order suites ].
	run := self runListedBy: (self linesOfReports: reported in: aJUnitReader).
	run order suites do: [ :each | each seed: (aJUnitReader seedOf: each name) ].
	listed
		with: (reported flatCollect: [ :each | aJUnitReader testsOf: each ])
		do: [ :test :known | test ifNotNil: [ run resultOf: test put: known third ] ].
	^ run
		  order: (self orderOf: run order suites , others as: names);
		  origin: (self originOfReportsWithSeed: aSeed);
		  yourself
]

{ #category : 'recording' }
TORecorder >> runFromReports: aJUnitReader [

	^ self runFromPackages: aJUnitReader suiteNames seed: nil reports: aJUnitReader
]

{ #category : 'private' }
TORecorder >> runListedBy: requestLines [
	"I keep in listed what the image answered for each test of the request: the test, or nil when it has none."

	| run suites |
	run := TORun new.
	suites := OrderedCollection new.
	listed := OrderedCollection new.
	(runner list: requestLines) do: [ :each |
			each first = 'broken' ifTrue: [ TOError signal: 'The image could not list its tests: ' , each second ].
			each first = 'image' ifTrue: [ run imageVersion: each second ].
			each first = 'vm' ifTrue: [ run vmVersion: each second ].
			each first = 'missing' ifTrue: [
					listed add: nil.
					missing add: each second ].
			each first = 'suite' ifTrue: [
					suites add: {
							each second.
							(each allButFirst: 2).
							OrderedCollection new } ].
			each first = 'test' ifTrue: [
					listed add: (TOTest
							 builderName: each second
							 className: each third
							 selector: each fourth
							 index: each fifth asInteger
							 label: each sixth).
					suites last third add: listed last ] ].
	^ run
		  order: (TOOrder suites: (suites collect: [ :each |
								    (TOSuite named: each first tests: each third resources: each second)
									    seed: seed;
									    yourself ]));
		  deprecationsAsErrors: deprecationsAsErrors;
		  yourself
]

{ #category : 'recording' }
TORecorder >> runOrder: anOrder [
	"The run holds the tests that began, and says so when it stopped before its end."

	| log run |
	log := runner logOf: ((TOPlan order: anOrder)
			        deprecationsAsErrors: deprecationsAsErrors;
			        yourself).
	missing addAll: (log missingTests collect: [ :each | each name ]).
	self readFailuresOf: log.
	run := log asRun.
	(run isInterrupted and: [ run order suites isEmpty ]) ifTrue: [ TOError signal: 'No test ran: ' , run interruption ].
	^ run
		  deprecationsAsErrors: deprecationsAsErrors;
		  origin: 'recorded by running the tests';
		  yourself
]

{ #category : 'recording' }
TORecorder >> runPackages: names [
	"A name may be a regular expression that chooses packages, as on the command line of Pharo."

	^ self runOrder: (self orderOfPackages: names)
]

{ #category : 'recording' }
TORecorder >> runSuite: aTestSuite [
	"The tests of the suites that a suite holds run as one suite, as SUnit does."

	^ self runOrder:
		  (TOOrder suites: { (TOSuite named: aTestSuite name asString tests: (self testsOfCases: (self casesOf: aTestSuite))) })
]

{ #category : 'accessing' }
TORecorder >> runner: anObject [

	runner := anObject
]

{ #category : 'accessing' }
TORecorder >> seed: anInteger [

	seed := anInteger
]

{ #category : 'private' }
TORecorder >> seedLines [

	^ seed ifNil: [ #(  ) ] ifNotNil: [
			  { {
				  'seed'.
				  seed } } ]
]

{ #category : 'private' }
TORecorder >> signalNoPlaceFor: aTestCase because: aString [

	TOError signal: ('No copy of the image can run {2}: the suite of the class {1} {3}' format: {
				 aTestCase class name.
				 aTestCase nameForReport.
				 aString })
]

{ #category : 'private' }
TORecorder >> spareOf: aTestCase at: anIndex [
	"Answer the test at this place in one more suite of the class. It shows which objects the class makes for each suite. No test is recorded in this suite."

	| cases |
	cases := spares at: aTestCase class name ifAbsentPut: [ TOImageScript new casesBuiltBy: aTestCase class name ].
	^ (self casesLike: aTestCase in: cases) at: anIndex ifAbsent: [ nil ]
]

{ #category : 'private' }
TORecorder >> testAt: anIndex build: anInteger of: aTestCase [

	^ (TOTest
		   builderName: aTestCase class name
		   className: aTestCase class name
		   selector: aTestCase selector
		   index: anIndex
		   label: aTestCase nameForReport)
		  build: anInteger;
		  yourself
]

{ #category : 'recording' }
TORecorder >> testNamed: aString [
	"Answer the test with this name, as a report writes it. Only the image knows the place of a test with parameters among those of its class. Two of them can have the same name, and then I answer the first one."

	| test order |
	test := TOTest named: aString.
	(test label includes: $() ifFalse: [ ^ test ].
	order := (self runListedBy: { {
			          'class'.
			          test className } }) order.
	^ (order testsNamed: test name)
		  ifEmpty: [ TOError signal: ('The image has no test {1}' format: { aString }) ]
		  ifNotEmpty: [ :found | found first ]
]

{ #category : 'private' }
TORecorder >> testOf: aTestCase from: start in: builds comparedBy: aComparison [
	"Answer nil when no suite has a test that holds the same. I look first for a test that is the same without a doubt. The other comparison is for tests that an object on both sides holds: see TOComparison."

	{
		[ :each :index | aComparison is: each sameAs: aTestCase ].
		[ :each :index |
			(self spareOf: aTestCase at: index)
				ifNil: [ false ]
				ifNotNil: [ :spare | aComparison is: each sameAs: aTestCase builtAgainAs: spare ] ] } do: [ :block |
			start to: builds size do: [ :number |
					(self placeOf: aTestCase among: (self casesLike: aTestCase in: (builds at: number)) suchThat: block) ifNotNil: [ :place |
						^ self testAt: place build: number of: aTestCase ] ] ].
	^ nil
]

{ #category : 'private' }
TORecorder >> testOf: aTestCase in: builds comparedBy: aComparison [

	(self
		 testOf: aTestCase
		 from: 1
		 in: builds
		 comparedBy: aComparison) ifNotNil: [ :found | ^ found ].
	builds add: (TOImageScript new casesBuiltBy: aTestCase class name).
	^ (self
		   testOf: aTestCase
		   from: builds size
		   in: builds
		   comparedBy: aComparison) ifNil: [
			  self
				  signalNoPlaceFor: aTestCase
				  because:
					  (((self casesLike: aTestCase in: builds last) anySatisfy: [ :each | each nameForReport = aTestCase nameForReport ])
						   ifTrue: [ 'builds a test with this name, but the two do not hold the same objects' ]
						   ifFalse: [ 'does not build this test' ]) ]
]

{ #category : 'private' }
TORecorder >> testsOfCases: cases [
	"The tests of a class can share objects, and two of them can be the same instance or two alike. So one comparison sees all the cases, and the class builds its suite again when a case does not fit in the suites that it built before."

	| comparison built |
	comparison := TOComparison new.
	spares := Dictionary new.
	built := Dictionary new.
	^ cases collect: [ :case |
		  self testOf: case in: (built at: case class name ifAbsentPut: [ OrderedCollection new ]) comparedBy: comparison ]
]
