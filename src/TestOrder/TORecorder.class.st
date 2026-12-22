"
I make a run: from packages or a suite that I run, or from what a build of a CI left.

	(TORecorder on: (TOReplayer image: 'Pharo.image' asFileReference)) runPackages: #( 'Collections-Tests' ).
	(TORecorder on: TOThisImage new) runSuite: SetTest buildSuite.
	(TORecorder on: aReplayer) runFromConsole: aConsoleReader reports: aJUnitReader

I ask the image for the order in which its own command line runs the tests, because this order is not the same in all versions of Pharo. With the reports of a build, the order is the one of the reports.

`missing` answers the names of the packages and the tests that the run had and the image has not: a build may run other code than the image.
"
Class {
	#name : 'TORecorder',
	#superclass : 'Object',
	#instVars : [
		'runner',
		'missing',
		'seed',
		'deprecationsAsErrors',
		'listed'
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
	deprecationsAsErrors := false
]

{ #category : 'accessing' }
TORecorder >> missing [

	^ missing asArray
]

{ #category : 'recording' }
TORecorder >> orderOfPackages: names [

	^ (self runListedBy: (names asArray collect: [ :each |
				    {
					    'pattern'.
					    each } ]) , self seedLines) order
]

{ #category : 'recording' }
TORecorder >> runFromConsole: aConsoleReader reports: aJUnitReader [
	"Without reports, the order of the tests inside a package is the one that the image gives."

	^ self runFromPackages: aConsoleReader packages seed: aConsoleReader seed reports: aJUnitReader
]

{ #category : 'private' }
TORecorder >> runFromPackages: names seed: aSeed reports: aJUnitReader [

	| run |
	seed := aSeed.
	aJUnitReader ifNil: [
			^ (self runListedBy: (names collect: [ :each |
								    {
									    'package'.
									    each } ]) , self seedLines)
				  origin: 'the packages of a console, with the seed ' , aSeed asString;
				  yourself ].
	run := self runListedBy: (names flatCollect: [ :name |
				        { {
					        'suite'.
					        name } } , ((aJUnitReader testsOf: name) collect: [ :each |
						         {
							         'case'.
							         each first.
							         each second } ]) ]).
	run order suites do: [ :each | each seed: (aJUnitReader seedOf: each name) ].
	listed
		with: (names flatCollect: [ :each | aJUnitReader testsOf: each ])
		do: [ :test :reported | test ifNotNil: [ run resultOf: test put: reported third ] ].
	^ run
		  origin:
			  'the reports of a build, ' , (aSeed ifNil: [ 'in the order of their times' ] ifNotNil: [ 'with the seed ' , aSeed asString ]);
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

	| run |
	run := (runner logOf: ((TOPlan order: anOrder)
			         deprecationsAsErrors: deprecationsAsErrors;
			         yourself)) asRun.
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
TORecorder >> testsOfCases: cases [

	| script |
	script := TOImageScript new.
	^ cases collect: [ :case |
			  | alike |
			  alike := (script casesBuiltBy: case class name)
				           at: ('>>' join: {
							            case class name.
							            case selector })
				           ifAbsent: [ { case } ].
			  TOTest
				  builderName: case class name
				  className: case class name
				  selector: case selector
				  index: ((alike collect: [ :each | each nameForReport ]) indexOf: case nameForReport ifAbsent: [ 1 ])
				  label: case nameForReport ]
]
