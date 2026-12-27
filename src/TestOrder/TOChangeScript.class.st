"
I make the changes around a test, in a copy of the image. Like my superclass I am never used here: TOScriptWriter writes my methods as blocks of a script, so nothing is loaded into the copy.

	change second  time 3

This is a line of a plan, with tabs between the words: the kind, its value, the source, the steps, and names. `change:during:` calls the method for the kind, and `recordOf:` keeps what it needs to know.
To act at a step, I put other methods in the place of some methods of the system, such as `Time class>>#microsecondClockValue`, as long as the suite runs. They look who calls: only what the test does, itself or through other code or in a process that it started, is a step. SUnit and the processes that were there before go on as if I were not there. For the sends of the tested code I use MetaLinks. The source of the tested code is never changed.
The same methods are the code for a stock image: see TOCauseSnippet.
"
Class {
	#name : 'TOChangeScript',
	#superclass : 'TOImageScript',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'steps' }
TOChangeScript >> at: aPlace of: aRecord do: anAction [
	"A loop comes to the same place many times. Two notes for each place are enough."

	| number key |
	number := ((aRecord at: #counts) at: aPlace ifAbsent: [ 0 ]) + 1.
	(aRecord at: #counts) at: aPlace put: number.
	key := ' ' join: {
			       aPlace.
			       number asString }.
	(aRecord at: #count) < 5000 ifTrue: [
			aRecord at: #count put: (aRecord at: #count) + 1.
			((aRecord at: #kind) = 'watch' and: [ number < 3 and: [ (aRecord at: #notes) size < 400 ] ]) ifTrue: [
					(aRecord at: #notes) add: {
							(aRecord at: #count).
							key.
							#(  ) } ].
			((aRecord at: #steps) = 'all' or: [ ((aRecord at: #steps) substrings: ';') includes: key ]) ifTrue: [ anAction value ] ]
]

{ #category : 'collector' }
TOChangeScript >> atSendsOf: aRecord do: anAction during: aBlock [
	"The steps of this source are the sends in the named methods. A key names one: the method, which of its sends, and which time it runs, such as `FooTest>>#testBar 7 1`. The reflective layer of Pharo puts my block before a send, and does not change the source."

	| links |
	links := OrderedCollection new.
	((aRecord at: #names) collect: [ :each | self methodNamed: each ] as: OrderedCollection) do: [ :method |
			method ifNotNil: [
					(self sendsIn: method) withIndexDo: [ :node :index |
							| link place |
							place := ' ' join: {
									         method printString.
									         index asString }.
							link := MetaLink new
								        metaObject: [ self at: place of: aRecord do: anAction ];
								        selector: #value;
								        control: #before;
								        yourself.
							links add: link.
							(self nodeBefore: node) link: link ] ] ].
	aBlock ensure: [ links do: [ :each | each uninstall ] ]
]

{ #category : 'steps' }
TOChangeScript >> atStepsOf: aRecord do: anAction during: aBlock [
	"A step is a call that the test makes, itself or through other code or in a process that it started, to one of the methods of the source. When the step is chosen, the action answers in the place of the method. What the action itself calls is not a step."

	| busy |
	busy := aRecord at: #busy.
	self
		replace: (self methodsOfSource: (aRecord at: #source))
		with: [ :call |
				| process |
				process := Processor activeProcess.
				(busy includes: process)
					ifTrue: [ self proceed: call ]
					ifFalse: [
							busy add: process.
							[
								(self isChosen: call in: aRecord)
									ifTrue: [ anAction value: call ]
									ifFalse: [ self proceed: call ] ] ensure: [ busy remove: process ifAbsent: [ nil ] ] ] ]
		during: aBlock
]

{ #category : 'changes' }
TOChangeScript >> awaitNextSecond: aRecord during: aBlock [
	"Really wait, until the clock has just passed to the next second. So nothing is there that could not be there without me. With the value `control` the test waits too, but in the middle of a second."

	self awaitStartOfSuiteIn: aRecord.
	self
		atStepsOf: aRecord
		do: [ :call |
				self awaitSecondIn: aRecord.
				self proceed: call ]
		during: aBlock
]

{ #category : 'changes' }
TOChangeScript >> awaitSecondIn: aRecord [
	"Wait with delays: a loop that looks at the clock again and again makes so many objects that the garbage collector runs, which can be a cause of its own."

	| isControl second |
	isControl := (aRecord at: #value) = 'control'.
	second := Time microsecondClockValue // 1000000.
	(Delay forMilliseconds: (isControl
			  ifTrue: [ 150 ]
			  ifFalse: [ 1000 - (Time microsecondClockValue \\ 1000000 // 1000) ])) wait.
	[ isControl or: [ Time microsecondClockValue // 1000000 > second ] ] whileFalse: [ (Delay forMilliseconds: 1) wait ]
]

{ #category : 'changes' }
TOChangeScript >> awaitStartOfSuiteIn: aRecord [
	"The suite starts shortly before the end of a second, so that the wait at the step is short."

	| start |
	start := (aRecord at: #value) = 'control'
		         ifTrue: [ 200 ]
		         ifFalse: [ 850 ].
	[ Time microsecondClockValue \\ 1000000 // 1000 between: start and: start + 40 ] whileFalse: [ (Delay forMilliseconds: 10) wait ]
]

{ #category : 'changing' }
TOChangeScript >> change: aRecord during: aBlock [
	"A kind is one thing of the world around the test. Most of them act at some of the steps that a source gives, such as each look at the clock. The others hold from the start of the suite to its end."

	| kinds |
	kinds := Dictionary new.
	kinds
		at: 'watch' put: [ self watch: aRecord during: aBlock ];
		at: 'collector' put: [ self collect: aRecord during: aBlock ];
		at: 'second' put: [ self awaitNextSecond: aRecord during: aBlock ];
		at: 'files' put: [ self lag: aRecord during: aBlock ];
		at: 'pause' put: [ self pause: aRecord during: aBlock ];
		at: 'date' put: [ self shift: aRecord during: aBlock ];
		at: 'midnight' put: [ self cross: aRecord during: aBlock ];
		at: 'digits' put: [ self coarsen: aRecord during: aBlock ];
		at: 'zone' put: [ self moveZone: aRecord during: aBlock ];
		at: 'seed' put: [ self seed: aRecord during: aBlock ];
		at: 'hash' put: [ self useUpHashes: aRecord during: aBlock ];
		at: 'folder' put: [ self order: aRecord during: aBlock ];
		at: 'file' put: [ self meddle: aRecord during: aBlock ];
		at: 'port' put: [ self takePort: aRecord during: aBlock ];
		at: 'variable' put: [ self hideVariable: aRecord during: aBlock ];
		at: 'network' put: [ self cutNetwork: aRecord during: aBlock ].
	(kinds at: (aRecord at: #kind)) value
]

{ #category : 'kinds' }
TOChangeScript >> coarsen: aRecord during: aBlock [
	"The value says how many of the last digits of the microseconds are zero. The digit before them is not, so that there are not more of them. Clocks of this kind exist, and each clock gives such a number now and then. The clock has just made a step at the first look, so all the looks before its next step give the same time. For the control, a second number in the value takes the place of the zeros."

	| numbers unit shown |
	numbers := (aRecord at: #value) substrings collect: [ :each | each asInteger ].
	unit := 10 raisedTo: numbers first.
	numbers size = 1 ifTrue: [ numbers := numbers , #( 0 ) ].
	shown := Dictionary new.
	self
		atStepsOf: aRecord
		do: [ :call |
				| step now last |
				step := unit.
				call third selector = #millisecondClockValue ifTrue: [ step := unit // 1000 max: 1 ].
				call first == File ifTrue: [ step := 1 ].
				step = 1
					ifTrue: [ self proceed: call ]
					ifFalse: [
							now := self proceed: call.
							last := shown at: call third selector ifAbsent: [ { (now - step) } ].
							now - last first < step ifFalse: [
									last := {
										        now.
										        (now // step) }.
									last second \\ 10 = 0 ifTrue: [ last at: 2 put: last second + 1 ].
									shown at: call third selector put: last ].
							last second * step + (numbers second * step // unit) ] ]
		during: aBlock
]

{ #category : 'changes' }
TOChangeScript >> collect: aRecord during: aBlock [
	"Run the collector right before a send. The virtual machine can do it at any place where the code makes an object. With the value `control` the test waits as long as the collector would run."

	| actions |
	actions := Dictionary new.
	actions
		at: 'full' put: [ Smalltalk garbageCollect ];
		at: 'young' put: [ Smalltalk garbageCollectMost ];
		at: 'control' put: [ (Delay forMilliseconds: 100) wait ].
	self atSendsOf: aRecord do: (actions at: (aRecord at: #value)) during: aBlock
]

{ #category : 'kinds' }
TOChangeScript >> cross: aRecord during: aBlock [
	"The value is a date, as a year, a month and a day. The clock shows half a second before this day begins when the test makes its first step, and the day has begun at the chosen step. The clock goes on between two steps, and never back. For the control, the value also has an hour, a minute and a second, and the clock comes to this moment in the same way."

	| numbers seconds first |
	numbers := (aRecord at: #value) substrings collect: [ :each | each asInteger ].
	numbers size = 3 ifTrue: [ numbers := numbers , #( 0 0 0 ) ].
	first := (aRecord at: #steps) asInteger.
	aRecord at: #steps put: 'all'.
	self
		atStepsOf: aRecord
		do: [ :call |
				| late |
				seconds ifNil: [
						[ Time microsecondClockValue \\ 1000000 between: 400000 and: 500000 ] whileFalse: [ (Delay forMilliseconds: 10) wait ].
						seconds := (DateAndTime
							            year: numbers first
							            month: numbers second
							            day: numbers third
							            hour: numbers fourth
							            minute: numbers fifth
							            second: numbers sixth) asSeconds - 1 - DateAndTime now asSeconds ].
				late := (aRecord at: #count) >= first
					        ifTrue: [ 1 ]
					        ifFalse: [ 0 ].
				self moved: (self proceed: call) by: seconds + late for: call ]
		during: aBlock
]

{ #category : 'kinds' }
TOChangeScript >> cutNetwork: aRecord during: aBlock [
	"The names of this computer are still found."

	self
		atStepsOf: aRecord
		do: [ :call |
				(self isNameOfThisComputer: call second first)
					ifTrue: [ self proceed: call ]
					ifFalse: [ self outside: aRecord do: [ (Smalltalk globals at: #NameLookupFailure) signalFor: call second first ] ] ]
		during: aBlock
]

{ #category : 'steps' }
TOChangeScript >> framesOfStepFrom: aContext in: aRecord [
	"Answer the methods that led to the step, the innermost first, each with the code and the position in it. Answer none when it is not the test that makes the step: this script or SUnit does, or a process that was there before. A generator of random numbers that takes its seed from the clock is a matter of `random` only: with a clock that is changed, it could give the same numbers each time. My own methods are among the callers when the test handles an error that I signaled, and then goes on. A resource is made ready before the test, and then the methods below its own tell nothing about it. I keep no context, because they go on."

	| frames context isOfTest isSeed resourceSize |
	frames := OrderedCollection new.
	isOfTest := false.
	isSeed := false.
	resourceSize := nil.
	context := aContext.
	[ context isNil or: [ self isBelowTheTest: context ] ] whileFalse: [
			(context receiver isKindOf: TestAsserter) ifTrue: [ isOfTest := true ].
			(context receiver isKindOf: Random) ifTrue: [ isSeed := (aRecord at: #source) ~= 'random' ].
			(resourceSize isNil and: [ self isBelowTheResource: context ]) ifTrue: [ resourceSize := frames size ].
			context homeMethod == (aRecord at: #home) ifFalse: [
					frames add: {
							context homeMethod.
							context method.
							context executedPC } ].
			context := context sender ].
	(context isNil and: [ resourceSize isNil not ]) ifTrue: [ frames := frames first: resourceSize ].
	^ (isSeed not and: [ isOfTest or: [ context isNil and: [ ((aRecord at: #others) includes: Processor activeProcess) not ] ] ])
		  ifTrue: [ frames asArray ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'kinds' }
TOChangeScript >> hideVariable: aRecord during: aBlock [
	"The value is the name of an environment variable that another computer has not. I really remove it from this process, so a test that sets it finds its own value."

	| environment name value |
	environment := OSEnvironment current.
	name := aRecord at: #value.
	value := environment at: name ifAbsent: [ nil ].
	value ifNotNil: [ environment removeKey: name ].
	aBlock ensure: [ value ifNotNil: [ environment at: name put: value ] ]
]

{ #category : 'steps' }
TOChangeScript >> isBelowTheResource: aContext [
	"SUnit makes a resource ready here, and clears it."

	^ aContext homeMethod methodClass == TestResource class and: [ #( #makeAvailable #reset ) includes: aContext homeMethod selector ]
]

{ #category : 'steps' }
TOChangeScript >> isBelowTheTest: aContext [

	^ (aContext receiver isKindOf: TestExecutionEnvironment) or: [
		  (aContext receiver isKindOf: TestCase) and: [ #( #performTest #runCase #runCaseManaged ) includes: aContext selector ] ]
]

{ #category : 'changes' }
TOChangeScript >> isCall: call onOneOf: paths [
	"An entry of a folder is asked for with the folder and the name."

	| path |
	path := self pathIn: (call second at: (call third selector = #lookupDirectory:filename:
				          ifTrue: [ 2 ]
				          ifFalse: [ 1 ])).
	^ path isNotEmpty and: [ paths anySatisfy: [ :each | each endsWith: path ] ]
]

{ #category : 'steps' }
TOChangeScript >> isChosen: call in: aRecord [
	"The fourth part of a call is where it comes from. To find out who calls takes time, and a loop can wait for the clock, so I do not look any more after many steps."

	| frames |
	frames := (aRecord at: #count) > 5000
		          ifTrue: [ #(  ) ]
		          ifFalse: [ self framesOfStepFrom: call fourth in: aRecord ].
	frames isEmpty ifFalse: [
			aRecord at: #count put: (aRecord at: #count) + 1.
			((aRecord at: #kind) = 'watch' and: [ (aRecord at: #notes) size < 300 ]) ifTrue: [
					(aRecord at: #notes) add: {
							(aRecord at: #count).
							(self textOfCall: call).
							frames } ] ].
	^ (frames isEmpty and: [ (aRecord at: #count) <= 5000 or: [ (aRecord at: #steps) ~= 'all' ] ]) not and: [
		  self isStep: (aRecord at: #count) in: (aRecord at: #steps) ]
]

{ #category : 'kinds' }
TOChangeScript >> isNameOfThisComputer: aString [

	^ aString isEmpty or: [
			  aString first isDigit or: [
				  (aString asLowercase beginsWith: 'localhost') or: [ aString = (Smalltalk globals at: #NetNameResolver) localHostName ] ] ]
]

{ #category : 'steps' }
TOChangeScript >> isStep: aNumber in: aString [
	"The steps are `all`, or numbers such as `3 7`."

	^ aString = 'all' or: [ aString substrings includes: aNumber asString ]
]

{ #category : 'changes' }
TOChangeScript >> lag: aRecord during: aBlock [
	"The clock has just passed to the next second at the chosen step. A file that is opened for writing in the next milliseconds, as many as the value says, still has the second before: the system takes the time of its last tick for it. The times of files count seconds from the start of a minute."

	| first late isControl second start |
	first := (aRecord at: #steps) asInteger.
	aRecord at: #steps put: 'all'.
	isControl := (aRecord at: #value) = 'control'.
	late := Set new.
	self awaitStartOfSuiteIn: aRecord.
	self
		atStepsOf: aRecord
		do: [ :call |
				| isLate |
				(aRecord at: #count) = first ifTrue: [
						self awaitSecondIn: aRecord.
						start := Time microsecondClockValue.
						second := DateAndTime now asSeconds ].
				(start isNil or: [ isControl or: [ call first ~~ File ] ])
					ifTrue: [ self proceed: call ]
					ifFalse: [
							isLate := Time microsecondClockValue - start < ((aRecord at: #value) asInteger * 1000).
							(call third selector = #open:writable: and: [ call second second ]) ifTrue: [
									isLate
										ifTrue: [ late add: (self pathIn: call second first) ]
										ifFalse: [ late remove: (self pathIn: call second first) ifAbsent: [ nil ] ] ].
							(self isCall: call onOneOf: late)
								ifTrue: [ self timesIn: (self proceed: call) before: second for: call ]
								ifFalse: [ self proceed: call ] ] ]
		during: aBlock
]

{ #category : 'running' }
TOChangeScript >> makePlaceForTemporaryFiles [
	"Several copies run at the same time. Without a folder of its own for each of them, a test would meet the files of another copy, and that is one of the causes to search. macOS always names the same folder."

	| folder |
	folder := FileSystem workingDirectory asFileReference / 'temporary files'.
	folder ensureCreateDirectory.
	#( 'TMPDIR' 'TMP' 'TEMP' ) do: [ :each | OSEnvironment current at: each put: folder fullName ]
]

{ #category : 'changes' }
TOChangeScript >> meddle: aRecord during: aBlock [
	"Do what another image does that uses the same name in the folder for temporary files. What I leave there is deleted at the end."

	| file actions |
	file := FileLocator temp asFileReference resolve: (aRecord at: #names) first.
	actions := Dictionary new.
	actions
		at: 'remove' put: [ file ensureDeleteAll ];
		at: 'write' put: [
				file ensureDeleteAll.
				file writeStreamDo: [ :stream | stream nextPutAll: 'Another image wrote this.' ] ];
		at: 'fill' put: [
				file ensureCreateDirectory.
				file / 'file of another image' writeStreamDo: [ :stream | stream nextPutAll: 'Another image wrote this.' ] ].
	self
		atStepsOf: aRecord
		do: [ :call |
				(actions at: (aRecord at: #value)) value.
				self proceed: call ]
		during: [ aBlock ensure: [ file ensureDeleteAll ] ]
]

{ #category : 'steps' }
TOChangeScript >> methodInPlaceOf: aMethod calling: aBlock [
	"The source has a symbol where the block must stand, because a source cannot name an object."

	| names selector method |
	selector := aMethod selector.
	names := (1 to: aMethod numArgs) collect: [ :each | 'a' , each asString ].
	method := aMethod methodClass compiler compile: ('{1}
	^ #TestOrderBlock value: self value: {2} value: thisContext sender' format: {
				           (names isEmpty
					            ifTrue: [ selector ]
					            ifFalse: [ ' ' join: (selector keywords with: names collect: [ :keyword :name | keyword , ' ' , name ]) ]).
				           '{ ' , ('. ' join: names) , ' }' }).
	method literalAt: ((1 to: method numLiterals) detect: [ :each | (method literalAt: each) == #TestOrderBlock ]) put: aBlock.
	^ method
]

{ #category : 'steps' }
TOChangeScript >> methodsOfSource: aName [
	"Answer the class and the selector of each method that is a step of this source. Versions of Pharo differ, so some of them can be missing. The files have the time too, so they are of one source with the clock."

	| sources |
	sources := Dictionary new.
	sources
		at: 'time' put: (#( microsecondClockValue millisecondClockValue primUTCMicrosecondsClock ) collect: [ :each |
						 {
							 Time class.
							 each } ])
			, (#( open:writable: primFileAttribute:number: primFileAttributes:mask: primExists: primDeleteFile: createDirectory:
				    deleteDirectory: primOpendir: lookupDirectory:filename: ) collect: [ :each |
							 {
								 File class.
								 each } ]);
		at: 'wait' put: {
				{
					Delay.
					#schedule }.
				{
					BlockClosure.
					#newProcess } };
		at: 'folder' put: {
				{
					DiskStore.
					#directoryAt:nodesDo: }.
				{
					DiskStore.
					#basicEntry:path:nodesDo: } };
		at: 'environment' put: { {
				(OSEnvironment current class lookupSelector: #at:ifAbsent:) methodClass.
				#at:ifAbsent: } };
		at: 'name' put: { {
				(Smalltalk globals at: #NetNameResolver ifAbsent: [ nil ]) class.
				#addressForName:timeout: } };
		at: 'port' put: { {
				(Smalltalk globals at: #Socket ifAbsent: [ nil ]).
				#bindTo:port: } };
		at: 'random' put: { {
				Random.
				#useClockBasedSeed } };
		at: 'zone' put: { {
				DateAndTime class.
				#localTimeZone } }.
	^ sources at: aName
]

{ #category : 'changes' }
TOChangeScript >> moveZone: aRecord during: aBlock [
	"The value is a number of minutes, or `control` for the zone that is there. The system tells the times of the files in its own zone, so they move too."

	| zone minutes |
	zone := DateAndTime localTimeZone.
	minutes := (aRecord at: #value) = 'control'
		           ifTrue: [ zone offset asSeconds // 60 ]
		           ifFalse: [ (aRecord at: #value) asInteger ].
	self
		atStepsOf: aRecord
		do: [ :call |
				call first == File
					ifTrue: [ self moved: (self proceed: call) by: minutes * 60 - zone offset asSeconds for: call ]
					ifFalse: [ self proceed: call ] ]
		during: [
				DateAndTime localTimeZone: (TimeZone offset: (Duration minutes: minutes) name: 'Another time zone' abbreviation: 'ATZ').
				aBlock ensure: [ DateAndTime localTimeZone: zone ] ]
]

{ #category : 'kinds' }
TOChangeScript >> moved: anObject by: seconds for: call [
	"The attributes of a file have its times at the places 9 to 12, and an entry of a folder at 2 and 3. All of them count seconds."

	| selector |
	selector := call third selector.
	^ (#( #microsecondClockValue #primUTCMicrosecondsClock ) includes: selector)
		  ifTrue: [ anObject + (seconds * 1000000) ]
		  ifFalse: [
				  selector = #millisecondClockValue
					  ifTrue: [ anObject + (seconds * 1000) ]
					  ifFalse: [
							  selector = #primFileAttribute:number:
								  ifTrue: [
										  ((call second second between: 9 and: 12) and: [ anObject isInteger ])
											  ifTrue: [ anObject + seconds ]
											  ifFalse: [ anObject ] ]
								  ifFalse: [ self movedTimesIn: anObject by: seconds for: selector ] ] ]
]

{ #category : 'kinds' }
TOChangeScript >> movedTimesIn: anObject by: seconds for: aSelector [
	"The first entry of a folder comes in an array of its own."

	| places entry |
	entry := (anObject isArray and: [ anObject isNotEmpty and: [ anObject first isArray ] ])
		         ifTrue: [ anObject first ]
		         ifFalse: [ anObject ].
	places := {
		          (#lookupDirectory:filename: -> #( 2 3 )).
		          (#primFileAttributes:mask: -> #( 9 10 11 12 )) }
		          detect: [ :each | each key = aSelector ]
		          ifFound: [ :each | each value ]
		          ifNone: [ #(  ) ].
	entry isArray ifTrue: [
			places do: [ :each |
				(entry size >= each and: [ (entry at: each) isInteger ]) ifTrue: [ entry at: each put: (entry at: each) + seconds ] ] ].
	^ anObject
]

{ #category : 'collector' }
TOChangeScript >> nodeBefore: aSend [
	"Answer the node to put a link on, so that the link runs right before the send. The virtual machine of Pharo 13 loses the receiver of the outer send when code runs between a constant and the operator that takes it, as in `list add: 3 + 4`. So the link goes before the constants."

	| areConstants |
	areConstants := aSend selector isBinary
		                ifTrue: [
				                {
					                aSend receiver.
					                aSend arguments first } collect: [ :each |
					                each isLiteralNode or: [ #( 'nil' 'true' 'false' ) includes: each sourceCode ] ] ]
		                ifFalse: [ #( false false ) ].
	^ areConstants last
		  ifTrue: [
				  areConstants first
					  ifTrue: [ aSend receiver ]
					  ifFalse: [ aSend arguments first ] ]
		  ifFalse: [ aSend ]
]

{ #category : 'steps' }
TOChangeScript >> noteMethodsOf: aRecord during: aBlock [
	"Note which methods run, once each, of the test class in the names and of the code that it tests. Each method that ran is put back at once."

	self
		replace: (((self packagesAround: (aRecord at: #names) first) flatCollect: [ :each | each methods asArray ])
				 select: [ :each | each selector isBinary not and: [ each isPrimitive not and: [ (each sendsSelector: #thisContext) not ] ] ]
				 thenCollect: [ :each |
						 {
							 each methodClass.
							 each selector } ])
		with: [ :call |
				call third methodClass addSelectorSilently: call third selector withMethod: call third.
				(aRecord at: #notes) add: {
						0.
						call third printString.
						#(  ) }.
				self proceed: call ]
		during: aBlock
]

{ #category : 'kinds' }
TOChangeScript >> order: aRecord during: aBlock [
	"The system answers the files of a folder in an order of its own."

	self
		atStepsOf: aRecord
		do: [ :call |
				| nodes answer |
				nodes := OrderedCollection new.
				answer := self proceed: {
						          call first.
						          (call second allButLast copyWith: [ :node | nodes add: node copy ]).
						          call third.
						          call fourth }.
				nodes sort: [ :a :b | a first <= b first ].
				(aRecord at: #value) = 'backwards' ifTrue: [ nodes := nodes reversed ].
				self outside: aRecord do: [ nodes do: call second last ].
				answer ]
		during: aBlock
]

{ #category : 'steps' }
TOChangeScript >> outside: aRecord do: aBlock [
	"The code of the test that an action calls makes steps again."

	(aRecord at: #busy) remove: Processor activeProcess ifAbsent: [ nil ].
	^ aBlock ensure: [ (aRecord at: #busy) add: Processor activeProcess ]
]

{ #category : 'steps' }
TOChangeScript >> packagesAround: aName [
	"Answer the packages of a test class and of the classes that it inherits from, and those that the names of these packages say they test: `Foo-Tests` tests `Foo` and `Foo-Core`. I leave out the packages that run each step of this script itself."

	| names own |
	own := (((Smalltalk globals at: aName asSymbol ifAbsent: [ Object ]) withAllSuperclasses copyUpTo: TestAsserter) copyWithoutAll:
			        { TestCase. Object. ProtoObject }) collect: [ :each | each package name asString ].
	names := own collect: [ :each |
			         | parts |
			         parts := each splitOn: $-.
			         (parts size > 1 and: [ parts last beginsWith: 'Test' ])
				         ifTrue: [ '-' join: parts allButLast ]
				         ifFalse: [ each ] ].
	^ Object packageOrganizer packages select: [ :package |
		  | text |
		  text := package name asString.
		  (own includes: text) or: [
				  (names anySatisfy: [ :each | text = each or: [ text beginsWith: each , '-' ] ]) and: [
						  #( 'Kernel' 'Collections' 'System' 'Reflectivity' 'Files' 'FileSystem' 'AST' 'OpalCompiler' 'SUnit' 'UnifiedFFI'
						     'Threads' 'Random' 'Network' 'Slot' 'Debugging' 'Announcements' ) noneSatisfy: [ :each |
							  text beginsWith: each ] ] ] ]
]

{ #category : 'watching' }
TOChangeScript >> pathIn: anObject [

	^ [ anObject asByteArray utf8Decoded ]
		  on: Error
		  do: [ :error | anObject asString ]
]

{ #category : 'kinds' }
TOChangeScript >> pause: aRecord during: aBlock [
	"The whole image stands still, as it does when the computer gives its time to other programs. What waits for a time that is over goes on after that, all of it at once."

	self
		atStepsOf: aRecord
		do: [ :call |
				[
					| end |
					end := Time microsecondClockValue + ((aRecord at: #value) asInteger * 1000).
					[ Time microsecondClockValue < end ] whileTrue ] valueUnpreemptively.
				self proceed: call ]
		during: aBlock
]

{ #category : 'steps' }
TOChangeScript >> proceed: call [
	"A call has the receiver, the arguments, the method that it would have run, and the context that made it."

	^ call third valueWithReceiver: call first arguments: call second
]

{ #category : 'changing' }
TOChangeScript >> recordOf: fields [
	"Answer what a change needs to know while it is made. `home` is the method of this script: what it does itself is no act of the test. `others` are the processes that were there before the test."

	^ Dictionary new
		  at: #kind put: fields second;
		  at: #value put: fields third;
		  at: #source put: fields fourth;
		  at: #steps put: fields fifth;
		  at: #names put: (fields allButFirst: 5);
		  at: #count put: 0;
		  at: #counts put: Dictionary new;
		  at: #notes put: OrderedCollection new;
		  at: #busy put: IdentitySet new;
		  at: #others put: (IdentitySet withAll: Process allSubInstances);
		  at: #home put: thisContext homeMethod;
		  yourself
]

{ #category : 'steps' }
TOChangeScript >> replace: places with: aBlock during: anotherBlock [
	"Put a method that calls the block in the place of each of these methods, and put the very methods back at the end. A version of Pharo can lack some of them."

	| kept |
	kept := places
		        select: [ :each | each first isNotNil and: [ each first includesSelector: each second ] ]
		        thenCollect: [ :each | each first >> each second ].
	kept do: [ :each |
			each methodClass
				addSelectorSilently: each selector
				withMethod: (self methodInPlaceOf: each calling: [ :receiver :arguments :context |
							 aBlock value: {
									 receiver.
									 arguments.
									 each.
									 context } ]) ].
	anotherBlock ensure: [ kept do: [ :each | each methodClass addSelectorSilently: each selector withMethod: each ] ]
]

{ #category : 'running' }
TOChangeScript >> runSuite: steps log: aStream failures: failures memory: memory [
	"The changes surround the whole suite, so its resources are made ready under them. The blocks of the reflective layer are a part of the methods as long as they are there, so the places of a failure are read before they go."

	| records |
	records := steps select: [ :each | each first = 'change' ] thenCollect: [ :each | self recordOf: each ].
	self makePlaceForTemporaryFiles.
	self under: records asArray do: [
			self
				runTestsOf: steps
				log: aStream
				failures: failures
				memory: memory.
			(records anySatisfy: [ :each | (each at: #source) = 'send' ]) ifTrue: [
				failures copy withIndexDo: [ :each :index | failures at: index put: (self withTexts: each) ] ] ].
	records do: [ :each | self writeNotesOf: each on: aStream ]
]

{ #category : 'kinds' }
TOChangeScript >> seed: aRecord during: aBlock [
	"A generator without a seed takes one from the clock. Each of them gets a seed that is always the same one, and the generators that are there already too."

	Smalltalk globals at: #SharedRandom ifPresent: [ :class | class globalGenerator seed: (aRecord at: #value) asInteger ].
	self atStepsOf: aRecord do: [ :call | call first seed: (aRecord at: #value) asInteger + (aRecord at: #count) ] during: aBlock
]

{ #category : 'collector' }
TOChangeScript >> sendsIn: aMethod [
	"The compiler writes no send for `ifTrue:` and its like."

	^ aMethod ast allChildren select: [ :each | each isMessage and: [ each isInlined not ] ]
]

{ #category : 'kinds' }
TOChangeScript >> shift: aRecord during: aBlock [
	"The value is a date and a time, as numbers from the year to the second. The clock is set to it when the suite starts, and goes on from there. The times of the files are those of the system, so they move too."

	| seconds numbers |
	numbers := (aRecord at: #value) substrings collect: [ :each | each asInteger ].
	seconds := (DateAndTime
		            year: numbers first
		            month: numbers second
		            day: numbers third
		            hour: numbers fourth
		            minute: numbers fifth
		            second: numbers sixth) asSeconds - DateAndTime now asSeconds.
	self atStepsOf: aRecord do: [ :call | self moved: (self proceed: call) by: seconds for: call ] during: aBlock
]

{ #category : 'kinds' }
TOChangeScript >> takePort: aRecord during: aBlock [
	"Another program listens to the port right before the test does, at the same address. On Windows both of them may listen then, and the one that came first gets the connections."

	| socket |
	self
		atStepsOf: aRecord
		do: [ :call |
				(socket isNil and: [ call second last asString = (aRecord at: #value) ]) ifTrue: [
						socket := call first class newTCP.
						socket listenOn: call second last backlogSize: 5 interface: call second first ].
				self proceed: call ]
		during: [ aBlock ensure: [ socket ifNotNil: [ :each | each destroy ] ] ]
]

{ #category : 'watching' }
TOChangeScript >> textOfCall: call [
	"Say what the step is about. For a file: whether it is there, what is done, and its path."

	| receiver arguments selector path |
	receiver := call first.
	arguments := call second.
	selector := call third selector.
	^ receiver == File
		  ifTrue: [
				  path := self pathIn: arguments first.
				  ' ' join: {
						  ((File exists: path)
							   ifTrue: [ 'there' ]
							   ifFalse: [ 'absent' ]).
						  ((selector = #open:writable: and: [ arguments second ])
							   ifTrue: [ 'write' ]
							   ifFalse: [ (selector copyUpTo: $:) asString ]).
						  path } ]
		  ifFalse: [
				  (#( at:ifAbsent: addressForName:timeout: ) includes: selector)
					  ifTrue: [ arguments first asString ]
					  ifFalse: [
							  selector = #bindTo:port:
								  ifTrue: [ arguments second asString ]
								  ifFalse: [ selector asString ] ] ]
]

{ #category : 'collector' }
TOChangeScript >> textOfSend: aKey [

	| parts method |
	parts := aKey splitOn: Character space.
	method := self methodNamed: (' ' join: (parts allButLast: 2)).
	^ ': ' join: {
			  method printString.
			  (self textOfNode: ((self sendsIn: method) at: (parts last: 2) first asInteger)) }
]

{ #category : 'changes' }
TOChangeScript >> timesIn: anObject before: second for: call [
	"Take one second from the times that are the given second. See moved:by:for: for where they are. An entry of a folder comes in an array of its own."

	| entry places isTime |
	isTime := [ :each | each isInteger and: [ each \\ 60 = (second \\ 60) ] ].
	call third selector = #primFileAttribute:number: ifTrue: [
			places := (call second second between: 9 and: 12)
				          ifTrue: [ #( 1 ) ]
				          ifFalse: [ #(  ) ].
			entry := { anObject } ].
	call third selector = #primFileAttributes:mask: ifTrue: [ places := #( 9 10 11 12 ) ].
	call third selector = #lookupDirectory:filename: ifTrue: [ places := #( 2 3 ) ].
	entry ifNil: [
			entry := (anObject isArray and: [ anObject isNotEmpty and: [ anObject first isArray ] ])
				         ifTrue: [ anObject first ]
				         ifFalse: [ anObject ] ].
	(places isNil or: [ entry isArray not ]) ifFalse: [
			places do: [ :each |
				(entry size >= each and: [ isTime value: (entry at: each) ]) ifTrue: [ entry at: each put: (entry at: each) - 1 ] ] ].
	^ call third selector = #primFileAttribute:number:
		  ifTrue: [ entry first ]
		  ifFalse: [ anObject ]
]

{ #category : 'changing' }
TOChangeScript >> under: records do: aBlock [

	records isEmpty
		ifTrue: [ aBlock value ]
		ifFalse: [ self change: records first during: [ self under: records allButFirst do: aBlock ] ]
]

{ #category : 'kinds' }
TOChangeScript >> useUpHashes: aRecord during: aBlock [
	"The virtual machine gives the identity hashes one after the other, in a ring of some millions of numbers. The value has two of them that follow each other. After them, the objects of the test get the same hashes in each run, and so its sets and dictionaries hold their elements in the same order."

	| wanted last next count |
	wanted := (aRecord at: #value) substrings collect: [ :each | each asInteger ].
	last := 0.
	count := 0.
	[
		next := Object new identityHash.
		count := count + 1.
		(last = wanted first and: [ next = wanted last ]) or: [ count > 50000000 ] ] whileFalse: [ last := next ].
	aBlock value
]

{ #category : 'watching' }
TOChangeScript >> watch: aRecord during: aBlock [
	"Change nothing, and note each step of the source."

	| watches |
	watches := Dictionary new.
	watches
		at: 'send' put: [ self atSendsOf: aRecord do: [ ] during: aBlock ];
		at: 'method' put: [ self noteMethodsOf: aRecord during: aBlock ];
		at: 'hash' put: [ self watchHashes: aRecord during: aBlock ].
	(watches at: (aRecord at: #source) ifAbsent: [ [ self atStepsOf: aRecord do: [ :call | self proceed: call ] during: aBlock ] ]) value
]

{ #category : 'watching' }
TOChangeScript >> watchHashes: aRecord during: aBlock [
	"Note some places in the ring of the identity hashes: see useUpHashes:during:."

	1 to: 10 do: [ :index |
			(aRecord at: #notes) add: {
					index.
					(' ' join: {
							 Object new identityHash asString.
							 Object new identityHash asString }).
					#(  ) }.
			1000 timesRepeat: [ Object new identityHash ] ].
	aBlock value
]

{ #category : 'watching' }
TOChangeScript >> writeNotesOf: aRecord on: aStream [
	"The innermost methods and the outermost ones tell where a step is. Between them there can be a deep recursion."

	(aRecord at: #notes) do: [ :each |
			| frames |
			frames := each third.
			frames size > 30 ifTrue: [ frames := (frames first: 20) , (frames last: 10) ].
			self
				write: {
						'seen'.
						(aRecord at: #source).
						each first.
						each second } , (frames collect: [ :frame | self placeOf: frame first code: frame second pc: frame third ])
				on: aStream ].
	(aRecord at: #kind) = 'watch' ifTrue: [
			self
				log: {
						'count'.
						(aRecord at: #source).
						(aRecord at: #count) }
				on: aStream ]
]

{ #category : 'watching' }
TOChangeScript >> writeTextsOfSteps: requestPath to: answerPath [
	"Each line of the request has a word and what tells one step: `places` and the places of its methods, or `send` and its key. Answer the texts of the places, the innermost first."

	| stream |
	stream := self writeStreamOn: answerPath.
	(self linesIn: requestPath) do: [ :each |
			self
				write: { 'texts' } , (each first = 'send'
						 ifTrue: [ { (self textOfSend: each second) } ]
						 ifFalse: [
								 each allButFirst collect: [ :place |
										 [ self textOfPlace: place ]
											 on: Error
											 do: [ :error | '' ] ] ])
				on: stream ].
	self write: #( 'done' ) on: stream.
	stream close
]
