"
My methods are the code that runs in a copy of the image: they run an order of tests, list the tests of packages, and describe the state of the image.

A copy must stay as the user gave it, or a test may answer something else. So I am not loaded there. TOScriptWriter writes my methods as one piece of code in which each method is a block, and the copy evaluates it:

	(TOScriptWriter on: TOImageScript) sourceSending: #runPlan:log: arguments: #( 'plan.txt' 'log.txt' )

That works because my instance side keeps these rules, which a test checks:

- it has no instance variables, and `self` only receives messages that I implement, and is not used otherwise;
- a method answers with its last statement only;
- a method takes four arguments at most;
- nothing is used that a stock image of a supported version lacks, without a check.

A plan is a text file. Each line is a list of fields separated by tabs, and the first field says what the line is:

	deprecations as errors
	suite	name
	test	number	builder class	class	selector	index	build
	do	action	argument ...

The log uses the same form: `begin` and `end` lines around each test, a `failed` line before the `end` of a test that failed, `missing` for a test that the image has not, `failure` lines at the end, and `done` when the plan came to its end.

The state of a copy has two lines for a variable and for a global. The first one shows the value as a text, down to some depth. The second one, `variable contents` or `global contents`, has one number for all that the value holds, up to 50000 objects. So a change far inside a value is seen too, although the text does not show it.

The source of a failed statement is read after the last test, because reading can change what later tests see. So a `failed` line has only the places in the compiled methods, and the `failure` line has the text. When a run is stopped before its end, `writeTextsOfFailures:to:` finds the text from the places, in another copy. A method that was compiled during the run is not in that copy, so the failure then has no text.

"
Class {
	#name : 'TOImageScript',
	#superclass : 'Object',
	#category : 'TestOrder-Replay',
	#package : 'TestOrder',
	#tag : 'Replay'
}

{ #category : 'running' }
TOImageScript >> act: action memory: memory [
	"Do what the plan asks for between two tests. Only the runs that explain a failure have such steps."

	action first = 'snapshot' ifTrue: [ self writeStateTo: action second base: action third asInteger ].
	action first = 'details' ifTrue: [ self writeDetailsOf: (action allButFirst: 2) to: action second ].
	action first = 'keep' ifTrue: [ memory add: (self keep: action second named: action third) ].
	action first = 'restore' ifTrue: [
			memory do: [ :each | self restore: each ].
			memory removeAll ]
]

{ #category : 'state' }
TOImageScript >> behaviorNamed: aName [

	| class |
	class := Smalltalk globals at: (aName copyReplaceAll: ' class' with: '') asSymbol ifAbsent: [ nil ].
	^ (class ~~ nil and: [ aName endsWith: ' class' ])
		  ifTrue: [ class class ]
		  ifFalse: [ class ]
]

{ #category : 'failures' }
TOImageScript >> blocksOf: aCompiledCode [
	"Answer the blocks and the blocks inside them. Their order is the same in each copy of the image."

	| blocks |
	blocks := OrderedCollection new.
	aCompiledCode innerCompiledBlocksDo: [ :each |
			| block |
			block := (each isKindOf: BlockClosure)
				         ifTrue: [ each compiledBlock ]
				         ifFalse: [ each ].
			blocks add: block.
			blocks addAll: (self blocksOf: block) ].
	^ blocks
]

{ #category : 'snippets' }
TOImageScript >> caseNamed: names runningIn: aContext [
	"Answer the test case of this class and selector that is running, or nil. SUnit signals some failures after the test, such as the one of a process that the test forked, so the whole run of the case counts."

	| context |
	context := aContext.
	[
		context isNil or: [
				(#( #performTest #runCase #runCaseManaged ) includes: context selector) and: [
						(context receiver isKindOf: TestCase) and: [
							context receiver class name = names first and: [ context receiver selector asString = names second ] ] ] ] ] whileFalse: [
		context := context sender ].
	^ context ifNotNil: [ context receiver ]
]

{ #category : 'running' }
TOImageScript >> casesBuiltBy: className [
	"Answer the tests that the suite of the class holds, by class and selector: several cases of a parametrized test have the same ones."

	| cases |
	cases := Dictionary new.
	Smalltalk globals at: className asSymbol ifPresent: [ :class |
			class buildSuite tests do: [ :each |
					(cases
						 at: ('>>' join: {
									  each class name.
									  each selector })
						 ifAbsentPut: [ OrderedCollection new ]) add: each ] ].
	^ cases
]

{ #category : 'running' }
TOImageScript >> casesOf: steps [
	"Answer the test of each step, and nil for a step that is no test or a test that this image has not. A class builds its suite once, as in a normal run, and once more for each other instance of its tests that the suite holds."

	| built |
	built := Dictionary new.
	^ steps asArray collect: [ :step |
			  step first = 'test' ifTrue: [
					  | cases |
					  cases := built
						           at: (' ' join: {
									            step last.
									            step third })
						           ifAbsentPut: [ self casesBuiltBy: step third ].
					  (cases
						   at: ('>>' join: {
									    step fourth.
									    step fifth })
						   ifAbsent: [ #(  ) ]) at: step sixth asInteger ifAbsent: [ nil ] ] ]
]

{ #category : 'lines' }
TOImageScript >> decode: aString [

	^ (((aString copyReplaceAll: '%0D' with: String cr) copyReplaceAll: '%0A' with: String lf) copyReplaceAll: '%09' with: String tab)
		  copyReplaceAll: '%25'
		  with: '%'
]

{ #category : 'state' }
TOImageScript >> describe: anObject depth: anInteger on: aStream budget: budget [
	"I send no message to an object that I do not know, because an answer can change it: many accessors compute their value when they are read for the first time. The dots tell an object that I do not look into from its class, which I write as its name."

	| class |
	class := thisContext objectClass: anObject.
	budget at: 1 put: budget first - 1.
	(self isPrintedClass: class)
		ifTrue: [ aStream nextPutAll: (self textOfPrinted: anObject) ]
		ifFalse: [
				aStream
					nextPutAll: class name;
					nextPut: $(.
				((self isOpaqueClass: class) or: [ anInteger = 0 or: [ budget first < 0 ] ])
					ifTrue: [ aStream nextPutAll: '...' ]
					ifFalse: [
							self
								describeContentsOf: anObject
								depth: anInteger - 1
								on: aStream
								budget: budget ].
				aStream nextPut: $) ]
]

{ #category : 'state' }
TOImageScript >> describeContentsOf: anObject depth: anInteger on: aStream budget: budget [
	"The order inside a hashed collection depends on identity hashes, which differ from run to run, so I sort its elements."

	| class items |
	class := thisContext objectClass: anObject.
	items := OrderedCollection new.
	(class includesBehavior: HashedCollection)
		ifTrue: [
				(self elementsOfHashed: anObject) do: [ :each |
						budget first > 0 ifTrue: [
								items add: (String streamContents: [ :stream |
											 self
												 describe: each
												 depth: anInteger
												 on: stream
												 budget: budget ]) ] ].
				items sort: [ :a :b | a <= b ] ]
		ifFalse: [
				class allInstVarNames withIndexDo: [ :name :index |
						items add: (String streamContents: [ :stream |
									 stream
										 nextPutAll: name;
										 nextPutAll: ': '.
									 self
										 describe: (thisContext object: anObject instVarAt: index)
										 depth: anInteger
										 on: stream
										 budget: budget ]) ].
				1 to: ((thisContext objectSize: anObject) min: 200) do: [ :index |
						budget first > 0 ifTrue: [
								items add: (String streamContents: [ :stream |
											 self
												 describe: (thisContext object: anObject basicAt: index)
												 depth: anInteger
												 on: stream
												 budget: budget ]) ] ] ].
	items do: [ :each | aStream nextPutAll: each ] separatedBy: [ aStream nextPutAll: ', ' ]
]

{ #category : 'state' }
TOImageScript >> elementsOfHashed: anObject [
	"The empty places of the table are nil."

	| table |
	table := self slot: 'array' of: anObject.
	^ ((1 to: (thisContext objectSize: table)) collect: [ :each | thisContext object: table basicAt: each ]) reject: [ :each |
		  each == nil ]
]

{ #category : 'lines' }
TOImageScript >> encode: aString [
	"A field holds no tab and no line end, because these end it."

	^ (((aString copyReplaceAll: '%' with: '%25') copyReplaceAll: String tab with: '%09') copyReplaceAll: String lf with: '%0A')
		  copyReplaceAll: String cr
		  with: '%0D'
]

{ #category : 'failures' }
TOImageScript >> failure: aNumber from: anException in: aTestCase [
	"Keep where the test was. The source is read later, see writeFailure:on:."

	^ {
		  aNumber.
		  anException class name.
		  (self framesOf: aTestCase in: anException signalerContext).
		  (self textOf: anException) }
]

{ #category : 'listing' }
TOImageScript >> fieldsOf: aWord in: request [

	^ request asArray select: [ :each | each first = aWord ] thenCollect: [ :each | each second ]
]

{ #category : 'failures' }
TOImageScript >> framesOf: aTestCase in: aContext [
	"Answer the contexts in which the test itself was running, the innermost first, one for each method. The methods of TestCase and its superclasses are left out: a failed assertion is known by who sent it."

	| frames context |
	frames := OrderedCollection new.
	context := aContext.
	[ context isNil or: [ context receiver == aTestCase and: [ #( #performTest #runCase ) includes: context selector ] ] ]
		whileFalse: [
				(context receiver == aTestCase and: [
						 (TestCase includesBehavior: context method methodClass) not and: [
							 frames noneSatisfy: [ :each | each homeMethod == context homeMethod ] ] ]) ifTrue: [ frames add: context copy ].
				context := context sender ].
	^ frames
]

{ #category : 'state' }
TOImageScript >> hasMoreThanItsText: anObject [
	"A text is cut after 300 characters. The other values that I print are complete."

	| class |
	class := thisContext objectClass: anObject.
	^ (self isPrintedClass: class)
		  ifTrue: [ (class includesBehavior: String) and: [ anObject size > 300 ] ]
		  ifFalse: [ (self isOpaqueClass: class) not ]
]

{ #category : 'undoing' }
TOImageScript >> isKeptAsItIs: aClass [

	^ aClass isImmediateClass or: [
			  (#( UndefinedObject Process Semaphore Package PackageOrganizer SystemDictionary SystemEnvironment ) includes: aClass name)
				  or: [
						  {
							  Symbol.
							  Behavior.
							  CompiledCode.
							  BlockClosure.
							  Context } anySatisfy: [ :each | aClass includesBehavior: each ] ] ]
]

{ #category : 'state' }
TOImageScript >> isLeaf: anObject kinds: kinds [

	^ (self kindOf: (thisContext objectClass: anObject) in: kinds) first = #leaf
]

{ #category : 'state' }
TOImageScript >> isOpaqueClass: aClass [
	"What these hold is the state of the run, and says nothing about the image."

	^ (#( Process Semaphore Mutex Monitor Delay ExternalAddress WeakArray Ephemeron ProcessorScheduler MethodDictionary
	      Package PackageOrganizer SystemDictionary SystemEnvironment ) includes: aClass name) or: [
		  (aClass includesBehavior: BlockClosure) or: [ aClass includesBehavior: Context ] ]
]

{ #category : 'state' }
TOImageScript >> isPrintedClass: aClass [

	^ (#( SmallInteger LargePositiveInteger LargeNegativeInteger SmallFloat64 BoxedFloat64 Character True False UndefinedObject
	      ByteString WideString ByteSymbol WideSymbol ) includes: aClass name) or: [
		  (aClass includesBehavior: Behavior) or: [ aClass includesBehavior: CompiledCode ] ]
]

{ #category : 'undoing' }
TOImageScript >> keep: aKind named: aName [
	"Answer what restore: needs to put this part of the image back. I look at nothing else: in particular I do not read the source of a method, because that can be the very thing that hides the failure. For the contents of a variable I keep the variable and all that it holds, however deep."

	| graph value base |
	graph := IdentityDictionary new.
	base := aKind copyReplaceAll: ' contents' with: ''.
	value := base = 'method'
		         ifTrue: [ self methodNamed: aName ]
		         ifFalse: [
				         base = 'announcement'
					         ifTrue: [ self subscriptionsNamed: aName ]
					         ifFalse: [ self valueOf: base named: aName ] ].
	((#( 'variable' 'global' ) includes: base) and: [ value ~~ nil ]) ifTrue: [
			base = aKind
				ifTrue: [ self remember: value depth: 6 in: graph ]
				ifFalse: [ self rememberContentsOf: value in: graph ] ].
	^ {
		  base.
		  aName.
		  value.
		  ((base = 'method' and: [ value ~~ nil ]) ifTrue: [ value methodClass protocolNameOfSelector: value selector ]).
		  graph.
		  (base = 'global' and: [ Smalltalk globals includesKey: aName asSymbol ]) }
]

{ #category : 'state' }
TOImageScript >> kindOf: aClass in: kinds [
	"Answer how I read the objects of this class, and a number for its name. `kinds` remembers it, because the state has very many objects."

	^ kinds at: aClass ifAbsentPut: [
			  {
				  (((self isPrintedClass: aClass) or: [ self isOpaqueClass: aClass ])
					   ifTrue: [ #leaf ]
					   ifFalse: [
							   aClass isBits
								   ifTrue: [ #bits ]
								   ifFalse: [
										   (aClass includesBehavior: HashedCollection)
											   ifTrue: [ #hashed ]
											   ifFalse: [ #ordered ] ] ]).
				  (self numberOfText: aClass name asString).
				  (self isPrintedClass: aClass) } ]
]

{ #category : 'state' }
TOImageScript >> levelAfter: aLevel seen: seen kinds: kinds limit: aNumber [
	"Answer the objects that these ones hold and that are not in seen, and add them there. Stop when there are more than the limit."

	| next |
	next := OrderedCollection new.
	aLevel do: [ :each |
			next size > aNumber ifFalse: [
					(self partsOf: each kinds: kinds) do: [ :part |
							((self isLeaf: part kinds: kinds) or: [ seen includes: part ]) ifFalse: [
									seen add: part.
									next add: part ] ] ] ].
	^ next
]

{ #category : 'state' }
TOImageScript >> levelsIn: anObject kinds: kinds [
	"Answer the object, then the objects that it holds, then the ones that these hold, and so on. Each level goes one step further away. I answer complete levels only, and stop before the one that makes too many objects: a part of a level would not be the same part in each run, because the order in a hashed collection differs."

	| room levels seen level |
	room := 50000.
	levels := OrderedCollection new.
	seen := IdentitySet new.
	seen add: anObject.
	level := (self isLeaf: anObject kinds: kinds)
		         ifTrue: [ #(  ) ]
		         ifFalse: [ { anObject } ].
	[ level isEmpty or: [ level size > room ] ] whileFalse: [
			levels add: level.
			room := room - level size.
			level := self
				         levelAfter: level
				         seen: seen
				         kinds: kinds
				         limit: room ].
	^ levels
]

{ #category : 'lines' }
TOImageScript >> linesIn: aPath [
	"Answer the fields of each line."

	^ aPath asFileReference contents lines
		  select: [ :each | each isNotEmpty ]
		  thenCollect: [ :each | (each splitOn: Character tab) collect: [ :field | self decode: field ] ]
]

{ #category : 'listing' }
TOImageScript >> listCases: names package: aName on: aStream [
	"Find the exact names first. A report has the name that a test has after it ran, and some tests change their parameters, or lose their selector. Such a name is matched by the class and the selector, in the order in which the class builds its tests."

	| exact alike found taken take |
	exact := Dictionary new.
	alike := Dictionary new.
	(self placesInPackage: aName) do: [ :each |
			(exact
				 at: ('>>' join: {
							  each second.
							  each fifth })
				 ifAbsentPut: [ OrderedCollection new ]) add: each.
			(alike
				 at: ('>>' join: {
							  each second.
							  each third })
				 ifAbsentPut: [ OrderedCollection new ]) add: each.
			(alike at: each second , '>>nil' ifAbsentPut: [ OrderedCollection new ]) add: each ].
	taken := IdentitySet new.
	take := [ :places :key |
		        | place |
		        place := (places at: key ifAbsent: [ #(  ) ]) detect: [ :each | (taken includes: each) not ] ifNone: [ nil ].
		        place ifNotNil: [
				        taken add: place.
				        (places at: key) remove: place ].
		        place ].
	found := names collect: [ :each |
			         take value: exact value: ('>>' join: {
						          each first.
						          each second }) ].
	names with: found do: [ :name :place |
			(place ifNil: [
					 take value: alike value: ('>>' join: {
								  name first.
								  (name second copyUpTo: $() }) ])
				ifNil: [
						self
							write: {
									'missing'.
									('>>' join: {
											 name first.
											 name second }) }
							on: aStream ]
				ifNotNil: [ :one | self write: { 'test' } , one on: aStream ] ]
]

{ #category : 'listing' }
TOImageScript >> listNamedTests: steps on: aStream [

	self
		write: {
				'suite'.
				steps first second }
		on: aStream.
	self
		listCases: (steps allButFirst collect: [ :each |
					 {
						 each second.
						 each third } ])
		package: steps first second
		on: aStream
]

{ #category : 'listing' }
TOImageScript >> listPackages: request on: aStream [
	"A pattern that matches no package is missing, as a name that no package has."

	| names patterns present |
	patterns := self fieldsOf: 'pattern' in: request.
	names := (self fieldsOf: 'package' in: request) , (self packagesMatching: patterns).
	present := names select: [ :each | Object packageOrganizer hasPackage: each ].
	(names copyWithoutAll: present) , (patterns select: [ :each | (self packagesMatching: { each }) isEmpty ]) do: [ :each |
			self
				write: {
						'missing'.
						each }
				on: aStream ].
	(self suitesOfRunner: present seed: (self fieldsOf: 'seed' in: request)) do: [ :each |
		self listSuite: each key tests: each value on: aStream ]
]

{ #category : 'listing' }
TOImageScript >> listSuite: aName tests: tests on: aStream [

	self
		write: {
				'suite'.
				aName } , ((self resourcesOf: tests) collect: [ :each | each name ])
		on: aStream.
	self
		listCases: (tests collect: [ :each |
					 {
						 each class name.
						 each nameForReport } ])
		package: aName
		on: aStream
]

{ #category : 'listing' }
TOImageScript >> listTests: requestPath to: listPath [
	"The request names packages, or patterns that choose packages, and then I answer their tests in the order in which the command line of this image runs them. Or it names suites and their tests as a report names them, and then I answer these tests in that order. Or it names classes, and then I answer all the tests of each."

	| request stream |
	request := self linesIn: requestPath.
	stream := self writeStreamOn: listPath.
	[
		self
			write: {
					'image'.
					SystemVersion current asString }
			on: stream.
		self
			write: {
					'vm'.
					Smalltalk vm version lines last }
			on: stream.
		(self fieldsOf: 'class' in: request)
			ifNotEmpty: [ :names | names do: [ :each | self listTestsOfClass: each on: stream ] ]
			ifEmpty: [
					(request anySatisfy: [ :each | each first = 'suite' ])
						ifTrue: [ (self suitesIn: request) do: [ :each | self listNamedTests: each on: stream ] ]
						ifFalse: [ self listPackages: request on: stream ] ].
		self write: #( 'done' ) on: stream ]
		on: Error
		do: [ :error |
				self
					write: {
							'broken'.
							(': ' join: {
									 error class name.
									 (self textOf: error) }) }
					on: stream ].
	stream close
]

{ #category : 'listing' }
TOImageScript >> listTestsOfClass: aName on: aStream [
	"Another class of the package can build these tests too."

	self
		write: {
				'suite'.
				aName }
		on: aStream.
	Smalltalk globals at: aName asSymbol ifPresent: [ :class |
			(self placesInPackage: class package name)
				select: [ :each | each second = aName ]
				thenDo: [ :each | self write: { 'test' } , each on: aStream ] ]
]

{ #category : 'lines' }
TOImageScript >> log: fields on: aStream [
	"Each line reaches the disk at once, so the log of a run that is stopped tells where it was."

	self write: fields on: aStream.
	aStream flush
]

{ #category : 'running' }
TOImageScript >> logBreak: anError on: aStream [

	self
		log: {
				'broken'.
				(': ' join: {
						 anError class name.
						 (self textOf: anError) }) }
		on: aStream
]

{ #category : 'failures' }
TOImageScript >> logPlacesOf: aFailure on: aStream [
	"What textOfFrame: would read now is read later. Until then, tell where in its bytecodes each method was."

	self
		log: {
				'failed'.
				aFailure first.
				aFailure second.
				aFailure fourth } , (aFailure third collect: [ :each | self placeOf: each ])
		on: aStream
]

{ #category : 'running' }
TOImageScript >> logSystemOn: aStream [

	self
		log: {
				'image'.
				SystemVersion current asString }
		on: aStream.
	self
		log: {
				'vm'.
				Smalltalk vm version lines last }
		on: aStream
]

{ #category : 'state' }
TOImageScript >> methodNamed: aName [

	| parts |
	parts := aName splitOn: '>>#'.
	^ (self behaviorNamed: parts first) ifNotNil: [ :class | class methodDict at: parts second asSymbol ifAbsent: [ nil ] ]
]

{ #category : 'state' }
TOImageScript >> mixed: aNumber [
	"Answer another number of 30 bits. Without this, the numbers of two objects that exchange what they hold add up to the same sum."

	| one two |
	one := (aNumber bitXor: aNumber >> 15) * 739982445 bitAnd: 16r3FFFFFFF.
	two := (one bitXor: one >> 12) * 695872825 bitAnd: 16r3FFFFFFF.
	^ two bitXor: two >> 15
]

{ #category : 'state' }
TOImageScript >> numberOf: anObject knowing: numbers kinds: kinds [
	"The number changes when the object holds something with another class or other contents, or in another order. It does not change when the object holds a copy in the place of the original. The order in a hashed collection does not count. A part without a number counts by its class."

	| kind number |
	kind := self kindOf: (thisContext objectClass: anObject) in: kinds.
	number := kind second.
	kind first = #bits ifTrue: [
			1 to: (thisContext objectSize: anObject) do: [ :index |
			number := number * 1664525 + (thisContext object: anObject basicAt: index) bitAnd: 16r3FFFFFFF ] ].
	kind first = #hashed ifTrue: [
			(self elementsOfHashed: anObject) do: [ :each |
				number := number + (self mixed: (numbers at: each ifAbsent: [ self numberOfLeaf: each kinds: kinds ])) ] ].
	(kind first = #hashed
		 ifTrue: [ self slotsOfHashed: anObject ]
		 ifFalse: [ self partsOf: anObject kinds: kinds ]) do: [ :each |
		number := number * 1664525 + (numbers at: each ifAbsent: [ self numberOfLeaf: each kinds: kinds ]) bitAnd: 16r3FFFFFFF ].
	^ self mixed: number
]

{ #category : 'state' }
TOImageScript >> numberOfContents: anObject [
	"Answer one number for all that the object holds, however deep, as levelsIn:kinds: finds it. Two runs that hold the same have the same number. I number the furthest objects first, so the number of an object counts all that it holds further away. For what it holds at its own level or nearer, it counts the number of the round before. So I do more rounds, as long as they tell more objects apart. The objects of a level get their numbers together, because their order can differ from run to run."

	| kinds levels numbers different before rounds |
	kinds := IdentityDictionary new.
	levels := self levelsIn: anObject kinds: kinds.
	numbers := IdentityDictionary new.
	different := 0.
	before := -1.
	rounds := 0.
	[ different > before and: [ rounds < 8 ] ] whileTrue: [
			levels reverseDo: [ :level |
					| found |
					found := level collect: [ :each | self numberOf: each knowing: numbers kinds: kinds ].
					level with: found do: [ :each :number | numbers at: each put: number ] ].
			before := different.
			different := (IdentitySet withAll: numbers values) size.
			rounds := rounds + 1 ].
	^ numbers inject: (self numberOfLeaf: anObject kinds: kinds) into: [ :sum :each | sum + each ]
]

{ #category : 'state' }
TOImageScript >> numberOfLeaf: anObject kinds: kinds [
	"Many of them are nil or small numbers, so these come first. The class of the others counts too: a string can have the same text as a symbol, as a number or as the name of a class."

	| kind |
	kind := self kindOf: (thisContext objectClass: anObject) in: kinds.
	^ anObject == nil
		  ifTrue: [ 16r2F6E2B1 ]
		  ifFalse: [
				  kind third
					  ifFalse: [ kind second ]
					  ifTrue: [
							  (thisContext objectClass: anObject) == SmallInteger
								  ifTrue: [ (anObject bitAnd: 16r3FFFFFFF) + ((anObject >> 30 bitAnd: 16r3FFFFFFF) * 1664525) bitAnd: 16r3FFFFFFF ]
								  ifFalse: [
										  kind second * 1664525 + (self numberOfText: ((anObject isKindOf: String)
												    ifTrue: [ anObject ]
												    ifFalse: [ anObject printString ])) bitAnd: 16r3FFFFFFF ] ] ]
]

{ #category : 'state' }
TOImageScript >> numberOfText: aString [
	"The same text has the same number in each copy."

	^ (String stringHash: aString initialHash: 0) bitAnd: 16r3FFFFFFF
]

{ #category : 'failures' }
TOImageScript >> onOneLine: aString [

	^ ' ' join: (aString substrings: {
				   Character space.
				   Character tab.
				   Character cr.
				   Character lf })
]

{ #category : 'running' }
TOImageScript >> outcomeFor: anException [
	"Answer nil for an exception that is no result of a test, such as a notification: it goes on to who handles it."

	^ (anException isKindOf: TestSkipped)
		  ifTrue: [ 'skipped' ]
		  ifFalse: [
				  (anException isKindOf: TestFailure)
					  ifTrue: [ 'failed' ]
					  ifFalse: [ ((anException isKindOf: Error) or: [ anException isKindOf: Halt ]) ifTrue: [ 'error' ] ] ]
]

{ #category : 'running' }
TOImageScript >> outcomeOf: aTestCase number: aNumber failures: failures [

	| outcome |
	outcome := nil.
	[
		aTestCase runCaseManaged.
		outcome := aTestCase shouldPass
			           ifTrue: [ 'passed' ]
			           ifFalse: [ 'unexpected pass' ] ]
		on: Exception
		do: [ :exception |
				outcome := self outcomeFor: exception.
				(#( 'failed' 'error' ) includes: outcome) ifTrue: [
						aTestCase shouldPass
							ifTrue: [ failures add: (self failure: aNumber from: exception in: aTestCase) ]
							ifFalse: [ outcome := 'expected failure' ] ].
				outcome ifNil: [ exception pass ] ].
	^ outcome
]

{ #category : 'snippets' }
TOImageScript >> outcomeOfSnippet: aPath victim: aVictim failures: failures [
	"Read the file as the command st of Pharo reads it. The compiler alone takes some code that this command does not. A victim that should fail and passes makes the snippet itself signal a failure: see TOSnippet. The failure is read at once: when the snippet ends, it can take back what it changed in the test."

	| outcome |
	outcome := 'passed'.
	[
		(CodeImporter fileStream: aPath asFileReference readStream)
			parseChunks;
			evaluate ]
		on: Exception
		do: [ :exception |
				(self outcomeFor: exception) ifNil: [ exception pass ] ifNotNil: [ :found |
						| case |
						case := self caseNamed: aVictim allButFirst runningIn: exception signalerContext.
						outcome := case ifNotNil: [ found ] ifNil: [ 'unexpected pass' ].
						(case isNil and: [ ((self textOf: exception) beginsWith: 'Unexpected pass: ') not ]) ifTrue: [
							Error signal: 'the snippet failed outside of its last test: ' , (self textOf: exception) ].
						(case isNil or: [ found = 'skipped' ]) ifFalse: [
							failures add: (self withTexts: (self failure: aVictim first from: exception in: case)) ] ] ].
	^ outcome
]

{ #category : 'listing' }
TOImageScript >> packagesMatching: patterns [
	"The command line puts the names in a set and runs the packages in the order of that set, so I use a set too. A pattern that is the name of a package means this one only."

	| names |
	names := Set new.
	patterns do: [ :pattern |
			((Object packageOrganizer hasPackage: pattern) and: [
				 (Object packageOrganizer packageNamed: pattern) definedClasses isNotEmpty ])
				ifTrue: [ names add: pattern ]
				ifFalse: [
						| regex |
						regex := pattern asRegex.
						Object packageOrganizer packageNames do: [ :each | (regex matches: each) ifTrue: [ names add: each ] ] ] ].
	^ names asArray
]

{ #category : 'state' }
TOImageScript >> partsOf: anObject kinds: kinds [
	"Answer what the object holds. The table of a hashed collection has empty places, and its order differs from run to run."

	| class kind |
	class := thisContext objectClass: anObject.
	kind := (self kindOf: class in: kinds) first.
	^ kind = #ordered
		  ifTrue: [
				  ((1 to: class instSize) collect: [ :index | thisContext object: anObject instVarAt: index ])
				  , ((1 to: (thisContext objectSize: anObject)) collect: [ :index | thisContext object: anObject basicAt: index ]) ]
		  ifFalse: [
				  kind = #hashed
					  ifTrue: [ (self elementsOfHashed: anObject) , (self slotsOfHashed: anObject) ]
					  ifFalse: [ #(  ) ] ]
]

{ #category : 'failures' }
TOImageScript >> placeOf: aContext [

	^ self placeOf: aContext homeMethod code: aContext method pc: aContext executedPC
]

{ #category : 'failures' }
TOImageScript >> placeOf: aMethod code: aCompiledCode pc: anInteger [
	"Answer the method, its size, the place of its source, which of its blocks was running or 0, and the position in the bytecodes. No source is read for this."

	^ ' ' join: {
			  aMethod printString.
			  aMethod size asString.
			  aMethod sourcePointer asString.
			  ((self blocksOf: aMethod) identityIndexOf: aCompiledCode) asString.
			  anInteger asString }
]

{ #category : 'listing' }
TOImageScript >> placesInPackage: aName [
	"Answer what finds each test of the package again: builder class, class, selector, index, label."

	| places |
	places := OrderedCollection new.
	(Object packageOrganizer hasPackage: aName) ifTrue: [
			(Object packageOrganizer packageNamed: aName) definedClasses
				select: [ :each | each isTestCase and: [ each isAbstract not ] ]
				thenDo: [ :class |
						| counts |
						counts := Bag new.
						class buildSuite tests do: [ :case |
								| key |
								key := '>>' join: {
										       case class name.
										       case selector }.
								counts add: key.
								places add: {
										class name.
										case class name.
										case selector.
										(counts occurrencesOf: key).
										case nameForReport } ] ] ].
	^ places
]

{ #category : 'undoing' }
TOImageScript >> remember: anObject depth: anInteger in: graph [
	"Keep what the object and those it holds hold now. Classes and methods are left out: they have differences of their own."

	| class |
	class := thisContext objectClass: anObject.
	(anInteger = 0 or: [ graph size > 20000 or: [ (self isKeptAsItIs: class) or: [ graph includesKey: anObject ] ] ]) ifFalse: [
			| contents |
			self rememberObject: anObject in: graph.
			contents := graph at: anObject.
			contents first do: [ :each | self remember: each depth: anInteger - 1 in: graph ].
			class isBits ifFalse: [ contents second do: [ :each | self remember: each depth: anInteger - 1 in: graph ] ] ]
]

{ #category : 'undoing' }
TOImageScript >> rememberContentsOf: anObject in: graph [
	"Keep what all the objects hold that numberOfContents: reads. It reads the elements of a hashed collection and the text of a string, so I keep the table of the first and the string itself."

	| kinds |
	kinds := IdentityDictionary new.
	self rememberText: anObject in: graph.
	(self levelsIn: anObject kinds: kinds) do: [ :level |
			level do: [ :each |
					self rememberObject: each in: graph.
					(self kindOf: (thisContext objectClass: each) in: kinds) first = #hashed ifTrue: [
						self rememberObject: (self slot: 'array' of: each) in: graph ].
					(self partsOf: each kinds: kinds) do: [ :part | self rememberText: part in: graph ] ] ]
]

{ #category : 'undoing' }
TOImageScript >> rememberObject: anObject in: graph [

	graph at: anObject put: {
			((1 to: (thisContext objectClass: anObject) instSize) collect: [ :index | thisContext object: anObject instVarAt: index ]).
			((1 to: (thisContext objectSize: anObject)) collect: [ :index | thisContext object: anObject basicAt: index ]) }
]

{ #category : 'undoing' }
TOImageScript >> rememberText: anObject in: graph [
	"A string can be changed in place, a symbol cannot."

	| class |
	class := thisContext objectClass: anObject.
	((class includesBehavior: String) and: [ (class includesBehavior: Symbol) not ]) ifTrue: [
		self rememberObject: anObject in: graph ]
]

{ #category : 'running' }
TOImageScript >> resourcesOf: cases [

	| resources |
	resources := OrderedCollection new.
	cases do: [ :case |
		case ifNotNil: [ case resources do: [ :each | (resources includes: each) ifFalse: [ resources add: each ] ] ] ].
	^ resources asArray
]

{ #category : 'undoing' }
TOImageScript >> restore: kept [

	kept first = 'method' ifTrue: [ self restoreMethod: kept ].
	kept first = 'announcement' ifTrue: [ self restoreSubscriptions: kept ].
	(kept first = 'class' and: [ kept third isNil ]) ifTrue: [
		(self behaviorNamed: kept second) ifNotNil: [ :class | class removeFromSystem ] ].
	kept first = 'variable' ifTrue: [ self restoreVariable: kept ].
	kept first = 'global' ifTrue: [
			kept sixth
				ifTrue: [ Smalltalk globals at: kept second asSymbol put: kept third ]
				ifFalse: [ Smalltalk globals removeKey: kept second asSymbol ifAbsent: [ nil ] ] ].
	kept fifth keysAndValuesDo: [ :object :contents | self restoreContents: contents of: object ]
]

{ #category : 'undoing' }
TOImageScript >> restoreContents: contents of: anObject [
	"Write only what changed: some objects refuse a write."

	contents first withIndexDo: [ :each :index |
		(thisContext object: anObject instVarAt: index) == each ifFalse: [ thisContext object: anObject instVarAt: index put: each ] ].
	contents second withIndexDo: [ :each :index |
		(thisContext object: anObject basicAt: index) == each ifFalse: [ thisContext object: anObject basicAt: index put: each ] ]
]

{ #category : 'undoing' }
TOImageScript >> restoreMethod: kept [
	"Put the very method back. Compiling its source again would write a new stamp."

	| parts class |
	parts := kept second splitOn: '>>#'.
	class := self behaviorNamed: parts first.
	class ifNotNil: [
			kept third ifNil: [ class removeSelectorSilently: parts second asSymbol ] ifNotNil: [ :method |
					class addSelectorSilently: parts second asSymbol withMethod: method.
					class classify: parts second asSymbol under: kept fourth ] ]
]

{ #category : 'undoing' }
TOImageScript >> restoreSubscriptions: kept [
	"All the other subscriptions stay as they are, or undoing one of them would undo them all."

	| registry present |
	registry := SystemAnnouncer uniqueInstance instVarNamed: #registry.
	present := self subscriptionsNamed: kept second.
	present do: [ :each | (kept third identityIncludes: each) ifFalse: [ registry remove: each ] ].
	kept third do: [ :each | (present identityIncludes: each) ifFalse: [ registry add: each ] ]
]

{ #category : 'undoing' }
TOImageScript >> restoreVariable: kept [

	| parts class |
	parts := kept second splitOn: '>>'.
	class := self behaviorNamed: parts first.
	class ifNotNil: [
			class isMeta
				ifTrue: [ thisContext object: class instanceSide instVarAt: (class allInstVarNames indexOf: parts second) put: kept third ]
				ifFalse: [ (class classVariableNamed: parts second) value: kept third ] ]
]

{ #category : 'running' }
TOImageScript >> run: aTestCase number: aNumber log: aStream failures: failures [
	"The place of a failure is written at once, for a run that does not come to its end. I read the clock here, and not in a method that I call: TOChangeScript does not count my own looks at it."

	| start outcome |
	self
		log: {
				'begin'.
				aNumber }
		on: aStream.
	start := Time millisecondClockValue.
	outcome := self outcomeOf: aTestCase number: aNumber failures: failures.
	(failures isNotEmpty and: [ failures last first = aNumber ]) ifTrue: [ self logPlacesOf: failures last on: aStream ].
	self
		log: {
				'end'.
				aNumber.
				outcome.
				(Time milliseconds: Time millisecondClockValue since: start) }
		on: aStream
]

{ #category : 'running' }
TOImageScript >> runPlan: planPath log: logPath [
	"An error outside of the tests ends the run, but not the image, so the failures until then can still be told."

	| log lines failures memory isBroken |
	lines := self linesIn: planPath.
	log := self writeStreamOn: logPath.
	failures := OrderedCollection new.
	memory := OrderedCollection new.
	isBroken := false.
	self logSystemOn: log.
	[
		self treatingDeprecationsAsErrors: (lines anySatisfy: [ :each | each first = 'deprecations as errors' ]) during: [
				(self suitesIn: lines) do: [ :each |
						self
							runSuite: each
							log: log
							failures: failures
							memory: memory ] ] ]
		on: Error
		do: [ :error |
				isBroken := true.
				self logBreak: error on: log ].
	failures do: [ :each | self writeFailure: each on: log ].
	isBroken ifFalse: [ self log: #( 'done' ) on: log ].
	log close
]

{ #category : 'snippets' }
TOImageScript >> runSnippet: aPath victim: aVictim log: logPath [
	"Run the code of a snippet, which does not protect its last test, and write the log of a run of this test. The victim has its number in the order, the name of its class and its selector."

	| log failures outcome |
	log := self writeStreamOn: logPath.
	failures := OrderedCollection new.
	self logSystemOn: log.
	[
		outcome := self outcomeOfSnippet: aPath victim: aVictim failures: failures.
		self
			log: {
					'end'.
					aVictim first.
					outcome.
					0 }
			on: log.
		failures do: [ :each | self writeFailure: each on: log ].
		self log: #( 'done' ) on: log ]
		on: Error
		do: [ :error | self logBreak: error on: log ].
	log close
]

{ #category : 'running' }
TOImageScript >> runSuite: steps log: aStream failures: failures memory: memory [
	"TOChangeScript changes something around this."

	self
		runTestsOf: steps
		log: aStream
		failures: failures
		memory: memory
]

{ #category : 'running' }
TOImageScript >> runTestsOf: steps log: aStream failures: failures memory: memory [
	"I do what the command line of Pharo does for a package: build the tests, make the resources ready, run, reset the resources."

	| cases resources |
	cases := self casesOf: steps.
	resources := self resourcesOf: cases.
	self
		log: {
				'suite'.
				steps first second } , (resources collect: [ :each | each name ])
		on: aStream.
	resources do: [ :each | each isAvailable ifFalse: [ each signalInitializationError ] ].
	[
		CurrentExecutionEnvironment runTestsBy: [
				steps with: cases do: [ :step :case |
						case
							ifNotNil: [
									self
										run: case
										number: step second
										log: aStream
										failures: failures ]
							ifNil: [
									step first = 'test' ifTrue: [
											self
												log: {
														'missing'.
														step second }
												on: aStream ].
									step first = 'do' ifTrue: [ self act: step allButFirst memory: memory ] ] ] ] ] ensure: [
		resources do: [ :each | each reset ] ]
]

{ #category : 'state' }
TOImageScript >> slot: aName of: anObject [

	^ thisContext object: anObject instVarAt: ((thisContext objectClass: anObject) allInstVarNames indexOf: aName)
]

{ #category : 'state' }
TOImageScript >> slotsOfHashed: anObject [
	"Answer what a hashed collection holds beside its elements."

	^ ((thisContext objectClass: anObject) allInstVarNames reject: [ :each | #( 'array' 'tally' ) includes: each ]) asArray collect: [
		  :each | self slot: each of: anObject ]
]

{ #category : 'undoing' }
TOImageScript >> subscriptionsNamed: aName [

	^ (SystemAnnouncer uniqueInstance instVarNamed: #registry) subscriptions asArray select: [ :each |
		  (self textOfSubscription: each) = aName ]
]

{ #category : 'running' }
TOImageScript >> suitesIn: lines [
	"Answer the lines that make each suite, the line that names it first."

	| suites |
	suites := OrderedCollection new.
	lines do: [ :each |
			each first = 'suite' ifTrue: [ suites add: OrderedCollection new ].
			suites ifNotEmpty: [ suites last add: each ] ].
	^ suites
]

{ #category : 'listing' }
TOImageScript >> suitesOfRunner: packageNames seed: seeds [
	"Ask the runner itself: whether it sorts, whether it shuffles and with what differs from version to version, and what it prints about its seed is not always what it does. A subclass answers the tests in place of running them."

	| runner |
	runner := HDTestReport newAnonymousSubclass.
	runner class compile:
		('runSuite: aSuite ^ aSuite name -> aSuite {1} asArray' format: { ((HDTestReport >> #runAll sendsSelector: #shuffledTests)
				  ifTrue: [ 'shuffledTests' ]
				  ifFalse: [ 'tests' ]) }).
	seeds ifNotEmpty: [ runner shuffleSeed: seeds first asInteger ].
	^ (runner runPackages: packageNames) reject: [ :each | each isNil ]
]

{ #category : 'failures' }
TOImageScript >> textOf: anException [
	"The text of an exception is computed by the code under test, which can fail again."

	| text |
	text := [ anException messageText ifNil: [ anException description ] ]
		        on: Error
		        do: [ :error | 'its text fails with ' , error class name ].
	^ text asString truncateWithElipsisTo: 500
]

{ #category : 'failures' }
TOImageScript >> textOfCode: aCompiledCode in: aMethod pc: anInteger [

	^ ': ' join: {
			  aMethod printString.
			  (self textOfNode: (aCompiledCode sourceNodeForPC: anInteger)) }
]

{ #category : 'failures' }
TOImageScript >> textOfFrame: aContext [
	"Answer the method and the send that was running, on one line."

	^ [ self textOfCode: aContext method in: aContext homeMethod pc: aContext executedPC ]
		  on: Error
		  do: [ :error |
				  ' at ' join: {
						  aContext homeMethod printString.
						  aContext pc asString } ]
]

{ #category : 'failures' }
TOImageScript >> textOfNode: aNode [
	"Two statements of a method can have the same text. Then I also say which one it is, by its place in the source."

	| text alike |
	text := self onOneLine: aNode sourceCode.
	alike := aNode methodNode allChildren select: [ :each |
		         each class == aNode class and: [ (self onOneLine: each sourceCode) = text ] ].
	^ alike size < 2
		  ifTrue: [ text ]
		  ifFalse: [
				  '{1} (number {2} of {3})' format: {
						  text.
						  (alike count: [ :each | each stop <= aNode stop ]).
						  alike size } ]
]

{ #category : 'failures' }
TOImageScript >> textOfPlace: aPlace [
	"Answer for a place what textOfFrame: answered for its frame, or an empty text when the method here is not the one that ran. A method that was compiled during the run has its source after the end of the changes file, as this image has it, so the place of the source tells the two apart. Without a source there is nothing to tell."

	| parts method numbers |
	parts := aPlace splitOn: Character space.
	numbers := (parts last: 4) collect: [ :each | each asInteger ].
	method := self methodNamed: (' ' join: (parts allButLast: 4)).
	^ (method == nil or: [ method size ~= numbers first or: [ numbers second = 0 or: [ method sourcePointer ~= numbers second ] ] ])
		  ifTrue: [ '' ]
		  ifFalse: [
				  self
					  textOfCode: (numbers third = 0
							   ifTrue: [ method ]
							   ifFalse: [ (self blocksOf: method) at: numbers third ])
					  in: method
					  pc: numbers fourth ]
]

{ #category : 'state' }
TOImageScript >> textOfPrinted: anObject [
	"A symbol and a string can have the same letters, and so can a string of small characters and one that has room for wide ones. So I write which one it is."

	| class |
	class := thisContext objectClass: anObject.
	^ (class includesBehavior: String)
		  ifTrue: [
				  ((class includesBehavior: Symbol)
					   ifTrue: [ '#' ]
					   ifFalse: [
							   class name = #WideString
								   ifTrue: [ 'WideString ' ]
								   ifFalse: [ '' ] ]) , (anObject copyFrom: 1 to: (anObject size min: 300)) printString ]
		  ifFalse: [ anObject printString ]
]

{ #category : 'state' }
TOImageScript >> textOfSubscriber: anObject [

	| class |
	class := thisContext objectClass: anObject.
	^ (class includesBehavior: Behavior)
		  ifTrue: [ anObject name ]
		  ifFalse: [ 'an instance of ' , class name ]
]

{ #category : 'state' }
TOImageScript >> textOfSubscription: aSubscription [

	| action |
	action := self slot: 'action' of: aSubscription.
	^ '{1} to {2}{3}' format: {
			  (self textOfValue: (self slot: 'announcementClass' of: aSubscription) depth: 1).
			  (self textOfSubscriber: aSubscription subscriber).
			  (action isSymbol
				   ifTrue: [ '>>#' , action ]
				   ifFalse: [ '' ]) }
]

{ #category : 'state' }
TOImageScript >> textOfValue: anObject depth: anInteger [
	"The text has a limit, so I add the hash of the whole text when it is cut."

	| text budget |
	budget := Array with: 3000.
	text := String streamContents: [ :stream |
			        self
				        describe: anObject
				        depth: anInteger
				        on: stream
				        budget: budget ].
	^ text size > 2000
		  ifTrue: [
				  '... #' join: {
						  (text first: 2000).
						  text hash asString } ]
		  ifFalse: [ text ]
]

{ #category : 'running' }
TOImageScript >> treatingDeprecationsAsErrors: aBoolean during: aBlock [
	"The command line of Pharo does the same for --deprecations-as-errors, since Pharo 14."

	| reaction rewriting |
	(aBoolean and: [ Smalltalk globals includesKey: #NeverRewriteDeprecation ])
		ifFalse: [ aBlock value ]
		ifTrue: [
				reaction := Deprecation perform: #reaction.
				rewriting := Deprecation perform: #rewriting.
				Deprecation
					perform: #reaction: with: (Smalltalk globals at: #ErrorAtEndOfCompatibilityPeriodDeprecationReaction);
					perform: #rewriting: with: (Smalltalk globals at: #NeverRewriteDeprecation).
				aBlock ensure: [
						Deprecation
							perform: #reaction: with: reaction;
							perform: #rewriting: with: rewriting ] ]
]

{ #category : 'undoing' }
TOImageScript >> valueOf: aKind named: aName [

	| parts class |
	parts := aName splitOn: '>>'.
	class := aKind = 'variable' ifTrue: [ self behaviorNamed: parts first ].
	^ aKind = 'global'
		  ifTrue: [ Smalltalk globals at: aName asSymbol ifAbsent: [ nil ] ]
		  ifFalse: [
				  class ifNotNil: [
						  class isMeta
							  ifTrue: [ thisContext object: class instanceSide instVarAt: (class allInstVarNames indexOf: parts second) ]
							  ifFalse: [ (class classVariableNamed: parts second) value ] ] ]
]

{ #category : 'failures' }
TOImageScript >> withTexts: aFailure [
	"Read the source of the statements that failed now, and not at the end."

	^ {
		  aFailure first.
		  aFailure second.
		  (aFailure third collect: [ :each |
				   each isString
					   ifTrue: [ each ]
					   ifFalse: [ self textOfFrame: each ] ]).
		  aFailure fourth }
]

{ #category : 'lines' }
TOImageScript >> write: fields on: aStream [

	fields do: [ :each | aStream nextPutAll: (self encode: each asString) ] separatedBy: [ aStream nextPut: Character tab ].
	aStream nextPut: Character lf
]

{ #category : 'state' }
TOImageScript >> writeAnnouncementsOn: aStream [
	"Two subscriptions can be alike, so I count them."

	| counts |
	counts := (SystemAnnouncer uniqueInstance instVarNamed: #registry) subscriptions
		          collect: [ :each | self textOfSubscription: each ]
		          as: Bag.
	counts asSet do: [ :each |
			self
				write: {
						'announcement'.
						each.
						(counts occurrencesOf: each) }
				on: aStream ]
]

{ #category : 'state' }
TOImageScript >> writeClass: aClass on: aStream [
	"The methods of a trait user are its own, so I do not write the trait composition apart from its text."

	self
		write: {
				'class'.
				aClass name.
				(aClass superclass ifNil: [ 'nil' ] ifNotNil: [ :superclass | superclass name ]).
				aClass classLayout class name.
				(' ' join: (aClass slots collect: [ :each | each definitionString ])).
				(aClass isMeta
					 ifTrue: [ '' ]
					 ifFalse: [ ' ' join: aClass classVarNames asArray sort ]).
				aClass traitComposition printString.
				(aClass isMeta
					 ifTrue: [ '' ]
					 ifFalse: [
							 ' ' join: {
									 aClass package name.
									 aClass packageTag name } ]).
				(aClass isMeta
					 ifTrue: [ '' ]
					 ifFalse: [ (aClass comment ifNil: [ '' ]) hash ]) }
		on: aStream
]

{ #category : 'state' }
TOImageScript >> writeContents: aKind named: aName value: anObject on: aStream [
	"The text of a value stops at some depth. This line tells that something below it changed."

	(self hasMoreThanItsText: anObject) ifTrue: [
			self
				write: {
						(aKind , ' contents').
						aName.
						(self numberOfContents: anObject) }
				on: aStream ]
]

{ #category : 'state' }
TOImageScript >> writeDetailsOf: names to: aPath [
	"The names are those of methods. A method that is not there gives no line."

	| stream |
	stream := self writeStreamOn: aPath.
	names do: [ :each |
			(self methodNamed: each) ifNotNil: [ :method |
					self
						write: {
								'method'.
								each.
								(method methodClass protocolNameOfSelector: method selector).
								method timeStamp.
								method sourceCode }
						on: stream ] ].
	self write: #( 'done' ) on: stream.
	stream close
]

{ #category : 'failures' }
TOImageScript >> writeFailure: aFailure on: aStream [

	self
		log: {
				'failure'.
				aFailure first.
				aFailure second.
				(' < ' join: (self withTexts: aFailure) third).
				aFailure fourth }
		on: aStream
]

{ #category : 'state' }
TOImageScript >> writeGlobalsOn: aStream [

	Smalltalk globals associations do: [ :each |
			((thisContext objectClass: each value) includesBehavior: Behavior) ifFalse: [
					self
						write: {
								'global'.
								each key.
								(self textOfValue: each value depth: 3) }
						on: aStream.
					self
						writeContents: 'global'
						named: each key
						value: each value
						on: aStream ] ]
]

{ #category : 'state' }
TOImageScript >> writeMethodsOf: aClass base: aPosition on: aStream [
	"The time stamp of a method is in the file of its source, and it takes long to read them all. A method that was compiled since the image started has its source after the base, the size that the changes file had: only its stamp and source are read. The position of the others is enough to compare them."

	aClass methodDict keysAndValuesDo: [ :selector :method |
			| pointer |
			pointer := method sourcePointer.
			self
				write: {
						'method'.
						('>>#' join: {
								 aClass name.
								 selector }).
						(aClass protocolNameOfSelector: selector) } , ((pointer = 0 or: [
						  (SourceFiles fileIndexFromSourcePointer: pointer) = 2 and: [
							  (SourceFiles filePositionFromSourcePointer: pointer) >= aPosition ] ])
						 ifTrue: [
								 {
									 method timeStamp.
									 method sourceCode hash } ]
						 ifFalse: [
								 {
									 ''.
									 pointer } ])
				on: aStream ]
]

{ #category : 'state' }
TOImageScript >> writePackagesOn: aStream [

	Object packageOrganizer packages do: [ :each |
			self
				write: {
						'package'.
						each name.
						(' ' join: (each tags collect: [ :tag | tag name ] as: Array) sort) }
				on: aStream ]
]

{ #category : 'state' }
TOImageScript >> writeStateTo: aPath base: aPosition [

	| stream |
	stream := self writeStreamOn: aPath.
	Smalltalk globals allBehaviorsDo: [ :each |
			self writeClass: each on: stream.
			self writeMethodsOf: each base: aPosition on: stream.
			self writeVariablesOf: each on: stream ].
	self writeGlobalsOn: stream.
	self writePackagesOn: stream.
	self writeAnnouncementsOn: stream.
	self write: #( 'done' ) on: stream.
	stream close
]

{ #category : 'lines' }
TOImageScript >> writeStreamOn: aPath [

	aPath asFileReference ensureDelete.
	^ aPath asFileReference writeStream
]

{ #category : 'failures' }
TOImageScript >> writeTextsOfFailures: requestPath to: answerPath [
	"Each line of the request has the number of a failure and its places, the innermost first. Answer the number and the text, which is empty when one of the places has none."

	| stream |
	stream := self writeStreamOn: answerPath.
	(self linesIn: requestPath) do: [ :each |
			| texts |
			texts := (each allButFirst: 2) collect: [ :place |
					         [ self textOfPlace: place ]
						         on: Error
						         do: [ :error | '' ] ].
			self
				write: {
						'failure'.
						each second.
						((texts includes: '')
							 ifTrue: [ '' ]
							 ifFalse: [ ' < ' join: texts ]) }
				on: stream ].
	self write: #( 'done' ) on: stream.
	stream close
]

{ #category : 'state' }
TOImageScript >> writeVariable: aName value: anObject on: aStream [

	self
		write: {
				'variable'.
				aName.
				(self textOfValue: anObject depth: 4) }
		on: aStream.
	self
		writeContents: 'variable'
		named: aName
		value: anObject
		on: aStream
]

{ #category : 'state' }
TOImageScript >> writeVariablesOf: aClass on: aStream [
	"The variables that every class has, such as its method dictionary, are described elsewhere."

	aClass isMeta
		ifTrue: [
				aClass allInstVarNames withIndexDo: [ :name :index |
						index > Class instSize ifTrue: [
								self
									writeVariable: ('>>' join: {
												 aClass name.
												 name })
									value: (thisContext object: aClass instanceSide instVarAt: index)
									on: aStream ] ] ]
		ifFalse: [
				aClass classVariables do: [ :each |
						self
							writeVariable: ('>>' join: {
										 aClass name.
										 each name })
							value: each value
							on: aStream ] ]
]
