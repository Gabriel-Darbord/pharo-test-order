"
I take tests that pass, and find those that fail when one thing around them changes. This is what a project can run now and then, before such a test disturbs it.

	shake := TOShake on: ((TOReplayer image: 'Pharo.image' asFileReference) workers: 2; yourself).
	shake shakePackages: #( 'Zinc-Tests' ).
	shake findings

First I only look at what each test asks the world for. Then I run each test under a few changes of the things that it asked for, many tests one after the other in one copy of the image. Such a run is quick, but an earlier test can disturb a later one. So a TOCauseSearch looks at each test that failed there, alone in fresh copies. My findings are these searches, with a cause in each of them.

When the cause of one test holds for others too, they are in the `alike` of its search, and I do not search for each of them: see searchesEach:.
"
Class {
	#name : 'TOShake',
	#superclass : 'Object',
	#instVars : [
		'order',
		'replayer',
		'repeats',
		'kinds',
		'batchSize',
		'sights',
		'hits',
		'failing',
		'broken',
		'skipped',
		'findings',
		'runs',
		'logBlock',
		'lastLog',
		'milliseconds',
		'searchesEach',
		'unexplained'
	],
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'instance creation' }
TOShake class >> on: aReplayer [

	^ self new
		  replayer: aReplayer;
		  yourself
]

{ #category : 'accessing' }
TOShake >> batchSize: anInteger [
	"Tell how many tests run one after the other in one copy of the image, before another copy goes on."

	batchSize := anInteger
]

{ #category : 'running' }
TOShake >> batchesOf: jobs [

	^ (1 to: jobs size by: batchSize) collect: [ :each | jobs asArray copyFrom: each to: (each + batchSize - 1 min: jobs size) ]
]

{ #category : 'accessing' }
TOShake >> broken [
	"Answer the tests that stopped the image or took too long, each with the change, or with nil when it was without one."

	^ broken
]

{ #category : 'accessing' }
TOShake >> chance [
	"Answer the searches of the tests that failed under a change, or failed once without one, but for which no change decides each time."

	^ unexplained reject: [ :each | each isDisturbed ]
]

{ #category : 'private' }
TOShake >> chunksOfTests [

	| chunks |
	chunks := OrderedCollection new.
	self passingTests do: [ :each |
			(chunks isEmpty or: [ chunks last size = 10 or: [ chunks last first builderName ~= each builderName ] ]) ifTrue: [
				chunks add: OrderedCollection new ].
			chunks last add: each ].
	^ chunks
]

{ #category : 'shaking' }
TOShake >> confirm [
	"Each test runs alone now. A search makes the replayer slower when the test needs that."

	| workers |
	self log: ('Looking at {1} tests alone' format: { hits size }).
	workers := replayer workers.
	order tests
		select: [ :each | hits includesKey: each ]
		thenDo: [ :test | [ self explain: test ] ensure: [ replayer workers: workers ] ]
]

{ #category : 'accessing' }
TOShake >> disturbed [
	"Answer the searches of the tests that fail because of what a change does itself. They fail with its control too, so this could not happen without me."

	^ unexplained select: [ :each | each isDisturbed ]
]

{ #category : 'shaking' }
TOShake >> explain: aTest [
	"Many tests of a class can have one cause, such as a port that all of them use. The first one gets the whole search, and for the others I only check that the answer holds."

	| search |
	search := self searchFor: aTest.
	(self findingsLike: aTest) do: [ :each |
			(search isAnsweredBy: each sight: (sights at: aTest)) ifTrue: [
					runs := runs + search count.
					each alike add: aTest.
					^ self log: ('	{1}: the same as {2}' format: {
								   aTest name.
								   each victim name }) ] ].
	search confirm: (hits at: aTest) sight: (sights at: aTest).
	runs := runs + search count.
	self log: ('	{1}: {2}' format: {
				 aTest name.
				 (search causes
					  ifEmpty: [ 'nothing decides' ]
					  ifNotEmpty: [ :causes | ', ' join: (causes collect: [ :each | each change title ]) ]) }).
	(search isFound
		 ifTrue: [ findings ]
		 ifFalse: [ unexplained ]) add: search
]

{ #category : 'accessing' }
TOShake >> failing [
	"Answer the tests that failed two times without a change, so that I did not look at them, each with its last result."

	^ failing
]

{ #category : 'accessing' }
TOShake >> findings [
	"Answer a TOCauseSearch for each test that depends on something around it, with its causes."

	^ findings
]

{ #category : 'private' }
TOShake >> findingsLike: aTest [
	"Answer the findings that can hold for this test too, three at most. It failed under the same kinds of changes in the quick look, and is of the same class, or all of them are about a thing that classes share, such as a port."

	| changes alike |
	changes := hits at: aTest.
	(searchesEach or: [ changes isEmpty ]) ifTrue: [ ^ #(  ) ].
	alike := findings select: [ :each |
			         (self signatureOf: each suspects) = (self signatureOf: changes) and: [
					         each baseline isAlwaysPass and: [
						         each victim builderName = aTest builderName or: [ changes allSatisfy: [ :change | change isAboutSharedThing ] ] ] ] ].
	^ alike first: (3 min: alike size)
]

{ #category : 'accessing' }
TOShake >> foundCount [
	"Answer how many tests depend on something around them."

	^ findings inject: 0 into: [ :sum :each | sum + 1 + each alike size ]
]

{ #category : 'initialization' }
TOShake >> initialize [

	super initialize.
	repeats := 5.
	batchSize := 100.
	searchesEach := false.
	kinds := TOChange kinds.
	order := TOOrder suites: #(  ).
	sights := IdentityDictionary new.
	hits := IdentityDictionary new.
	failing := OrderedCollection new.
	broken := OrderedCollection new.
	skipped := OrderedCollection new.
	findings := OrderedCollection new.
	unexplained := OrderedCollection new.
	runs := 0.
	milliseconds := 0.
	logBlock := [ :text |  ]
]

{ #category : 'accessing' }
TOShake >> kinds [

	^ kinds
]

{ #category : 'accessing' }
TOShake >> kinds: aCollection [
	"Try only these: see TOChange class>>kinds."

	kinds := aCollection
]

{ #category : 'accessing' }
TOShake >> lastLog [
	"Answer the log of a run. It knows the versions of the image and of the virtual machine."

	^ lastLog
]

{ #category : 'private' }
TOShake >> log: aString [

	logBlock value: aString
]

{ #category : 'accessing' }
TOShake >> logTo: aBlock [
	"The block gets a text at each step."

	logBlock := aBlock
]

{ #category : 'accessing' }
TOShake >> milliseconds [

	^ milliseconds
]

{ #category : 'running' }
TOShake >> note: aJob [

	| change |
	change := aJob changes first.
	aJob isBroken ifTrue: [ aJob tests do: [ :each | broken add: each -> change ] ].
	aJob failedTests do: [ :each |
		(change canExplain: (aJob resultOf: each)) ifTrue: [ (hits at: each ifAbsentPut: [ OrderedCollection new ]) add: change ] ]
]

{ #category : 'running' }
TOShake >> noteEachTestOf: jobs [
	"The garbage collector can stop the image in one test of a job. The others did not run then, so each test of this job runs alone. A search can still find the step where it stops: see TOCauseSearch>>tryPartsOf:in:."

	| together single |
	together := jobs select: [ :each | each isBroken and: [ each tests size > 1 ] ].
	single := together flatCollect: [ :job | job tests collect: [ :each | TOJob tests: { each } changes: job changes ] ].
	self run: single.
	(jobs copyWithoutAll: together) , single do: [ :job |
			self note: job.
			job isBroken ifTrue: [ (hits at: job tests first ifAbsentPut: [ OrderedCollection new ]) add: job changes first ] ]
]

{ #category : 'accessing' }
TOShake >> order [
	"Answer the tests that I looked at."

	^ order
]

{ #category : 'private' }
TOShake >> passingTests [

	^ order tests select: [ :each | sights includesKey: each ]
]

{ #category : 'running' }
TOShake >> planOf: jobs [

	| plan |
	plan := TOPlan order: (TOOrder suites: (jobs collect: [ :each | each suite ])).
	jobs do: [ :each | plan run: each suite under: each changes ].
	^ plan
]

{ #category : 'running' }
TOShake >> read: jobs from: aLog [
	"Answer the jobs that must still run. The one that ran when the copy stopped runs once more, as the first one of another copy: what ran before it, or the time that all of them took, can be the reason."

	| begun |
	begun := aLog sights size.
	(jobs first: begun) withIndexDo: [ :each :index | each readFrom: aLog at: index ].
	aLog isDone ifTrue: [ ^ #(  ) ].
	begun = 0 ifTrue: [
			jobs first beBroken.
			^ jobs allButFirst ].
	^ jobs allButFirst: ((begun > 1 and: [ (jobs at: begun) isBroken ])
			   ifTrue: [ begun - 1 ]
			   ifFalse: [ begun ])
]

{ #category : 'accessing' }
TOShake >> repeats: anInteger [
	"Tell how many times a run is repeated to be sure of a cause."

	repeats := anInteger
]

{ #category : 'accessing' }
TOShake >> replayer: aReplayer [

	replayer := aReplayer
]

{ #category : 'running' }
TOShake >> run: jobs [
	"A test that uses a fixed port, or a file in a place that all copies share, must run in one copy at a time."

	| alone workers |
	alone := jobs select: [ :each | each tests anySatisfy: [ :test | (sights at: test ifAbsent: [ TOSight new ]) needsOneImage ] ].
	self runBatchesOf: (jobs copyWithoutAll: alone).
	workers := replayer workers.
	replayer workers: 1.
	[ self runBatchesOf: alone ] ensure: [ replayer workers: workers ]
]

{ #category : 'running' }
TOShake >> runBatchesOf: jobs [
	"When a copy stops before its end, another one goes on with the jobs that are left."

	| waiting |
	waiting := self batchesOf: jobs.
	[ waiting isEmpty ] whileFalse: [
			| round |
			round := waiting.
			waiting := OrderedCollection new.
			replayer
				run: (round collect: [ :each | self planOf: each ])
				do: [ :index :log |
						| rest |
						runs := runs + 1.
						lastLog := log.
						rest := self read: (round at: index) from: log.
						rest ifNotEmpty: [ waiting add: rest ] ]
				while: [ true ] ]
]

{ #category : 'accessing' }
TOShake >> runs [
	"Answer how many copies of the image ran."

	^ runs
]

{ #category : 'private' }
TOShake >> searchFor: aTest [

	^ (TOCauseSearch test: aTest copy replayer: replayer)
		  repeats: repeats;
		  changeClasses: kinds;
		  yourself
]

{ #category : 'accessing' }
TOShake >> searchesEach: aBoolean [
	"Tell whether each test gets a whole search, also when the cause of another one holds for it."

	searchesEach := aBoolean
]

{ #category : 'shaking' }
TOShake >> shake: anOrder [

	order := anOrder.
	milliseconds := [
		                self watch.
		                self watchNames.
		                self shakeEach.
		                (kinds includes: TOCollectorChange) ifTrue: [ self shakeWithCollector ].
		                self confirm ] timeToRun asMilliSeconds
]

{ #category : 'shaking' }
TOShake >> shakeEach [

	| jobs |
	jobs := OrderedCollection new.
	self passingTests do: [ :test |
			kinds do: [ :kind |
				(kind quickCandidatesFrom: (sights at: test)) do: [ :change | jobs add: (TOJob tests: { test } changes: { change }) ] ] ].
	self log: ('Running {1} tests under {2} changes' format: {
				 self passingTests size.
				 jobs size }).
	self run: jobs.
	jobs do: [ :each | self note: each ]
]

{ #category : 'shaking' }
TOShake >> shakePackages: names [
	"A name may be a regular expression that chooses packages."

	self shake: ((TORecorder on: replayer) orderOfPackages: names)
]

{ #category : 'shaking' }
TOShake >> shakeWithCollector [
	"The tests of one class run most of the same code, so I find the methods for ten of them at once."

	| jobs |
	self log: 'Running the tests with the garbage collector before each send'.
	jobs := self chunksOfTests collect: [ :each |
		        TOJob tests: each changes: { (TOWatch on: 'method' names: { each first builderName }) } ].
	self run: jobs.
	jobs := jobs
		        reject: [ :each | each isBroken or: [ (each sight detailsOf: 'method') isEmpty ] ]
		        thenCollect: [ :each |
		        TOJob tests: each tests changes: { (TOCollectorChange everywhereIn: (each sight detailsOf: 'method')) } ].
	self run: jobs.
	self noteEachTestOf: jobs
]

{ #category : 'private' }
TOShake >> signatureOf: changes [

	^ changes
		  collect: [ :each |
				  {
					  each kind.
					  each value } ]
		  as: Set
]

{ #category : 'accessing' }
TOShake >> skipped [
	"Answer the tests that were skipped, or that the image could not run."

	^ skipped
]

{ #category : 'shaking' }
TOShake >> watch [
	"A test that fails is tried three times more. When it passes then, it depends on something already."

	| failed again |
	self log: ('Watching what {1} tests ask for' format: { order size }).
	failed := (self watch: order tests) select: [ :each | each hasFailed ] thenCollect: [ :each | each tests first ].
	again := self watch: failed , failed , failed.
	failed do: [ :test |
			| jobs |
			jobs := again select: [ :each | each tests first == test ].
			(sights includesKey: test)
				ifTrue: [ hits at: test put: OrderedCollection new ]
				ifFalse: [ jobs detect: [ :each | each hasFailed ] ifFound: [ :job | failing add: test -> (job resultOf: test) ] ] ]
]

{ #category : 'running' }
TOShake >> watch: tests [
	"Answer the jobs. A test that passed gets its sight, and the others are sorted."

	| jobs |
	jobs := tests collect: [ :each | TOJob tests: { each } changes: TOWatch all ].
	self run: jobs.
	jobs do: [ :job |
			| test |
			test := job tests first.
			job isBroken
				ifTrue: [ broken add: test -> nil ]
				ifFalse: [
						job hasPassed ifTrue: [ sights at: test put: job sight ].
						(job hasPassed or: [ job hasFailed ]) ifFalse: [ skipped add: test ] ] ].
	^ jobs
]

{ #category : 'shaking' }
TOShake >> watchNames [
	"A second look tells which names of files are the same in each run."

	| jobs |
	jobs := self passingTests
		        reject: [ :each | (sights at: each) temporaryNamesMade isEmpty ]
		        thenCollect: [ :each | TOJob tests: { each } changes: TOWatch all ].
	self run: jobs.
	jobs do: [ :each | each hasPassed ifTrue: [ (sights at: each tests first) other: each sight ] ]
]
