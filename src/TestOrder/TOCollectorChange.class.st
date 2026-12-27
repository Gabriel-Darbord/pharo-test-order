"
I run the garbage collector right before a send of the test, or of the code that it tests. My steps are the sends of the methods in `names`.

	TOCollectorChange value: 'full' source: 'send' steps: 'FooTest>>#testBar 7 1' names: #( 'FooTest>>#testBar' )

The step above is the seventh send of the method, when it runs for the first time. The value is `full`, `young` for the collector that looks at new objects only, or `control` for a wait that takes as long.
"
Class {
	#name : 'TOCollectorChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOCollectorChange class >> candidatesFrom: aSight [
	"The first collector takes every object, the second one only the young ones, which is what happens most often. The full one is slow, so it does not run each time of a loop."

	| sends |
	sends := aSight placesToTry: 'send'.
	^ sends
		  ifEmpty: [ #(  ) ]
		  ifNotEmpty: [
				  {
					  (self
						   value: 'full'
						   source: 'send'
						   steps: (';' join: (sends collect: [ :each | each key ]))
						   names: aSight methodsWithSends).
					  (self
						   value: 'young'
						   source: 'send'
						   steps: 'all'
						   names: aSight methodsWithSends) } ]
]

{ #category : 'instance creation' }
TOCollectorChange class >> everywhereIn: methodNames [
	"The collector for young objects runs before each send in these methods."

	^ self
		  value: 'young'
		  source: 'send'
		  steps: 'all'
		  names: methodNames
]

{ #category : 'accessing' }
TOCollectorChange class >> kind [

	^ 'collector'
]

{ #category : 'choosing' }
TOCollectorChange class >> quickCandidatesFrom: aSight [
	"TOShake makes them for some tests at once: see everywhereIn:."

	^ #(  )
]

{ #category : 'testing' }
TOCollectorChange >> canExplain: aResult [
	"SUnit ends a test after a time limit. Many runs of the garbage collector take that long, and one does not."

	^ aResult exceptionName ~= 'TestTookTooMuchTime' or: [ (steps = 'all' or: [ steps includes: $; ]) not ]
]

{ #category : 'choosing' }
TOCollectorChange >> changesToConfirmIn: aSight [

	^ self class candidatesFrom: aSight
]

{ #category : 'accessing' }
TOCollectorChange >> chosenStepsIn: aSight [

	| all |
	all := aSight stepsOf: source.
	^ steps = 'all'
		  ifTrue: [ all ]
		  ifFalse: [
			  | keys |
			  keys := steps splitOn: $;.
			  all select: [ :each | keys includes: each key ] ]
]

{ #category : 'reducing' }
TOCollectorChange >> control [

	^ self withValue: 'control'
]

{ #category : 'describing' }
TOCollectorChange >> description [

	| place texts |
	place := ' before each send of the test, and of the code that it tests'.
	steps = 'all' ifFalse: [
			place := (steps occurrencesOf: $;) = 0
				         ifTrue: [ ' at one place' ]
				         ifFalse: [ ' at {1} places' format: { ((steps occurrencesOf: $;) + 1) } ] ].
	texts := {
		         ('young' -> 'The collector for young objects runs{1}.').
		         ('full' -> 'The garbage collector runs{1}.').
		         ('control' -> 'The test waits{1}, and no collector runs there.') } asDictionary.
	^ (texts at: value) format: { place }
]

{ #category : 'describing' }
TOCollectorChange >> howItHappens [

	^ 'The virtual machine runs the collector when its memory is full. That can be at any place where the code makes an object, and it changes with what ran before.'
]

{ #category : 'reducing' }
TOCollectorChange >> keysIn: aSight [

	^ (self chosenStepsIn: aSight) collect: [ :each | each key ]
]

{ #category : 'private' }
TOCollectorChange >> methodIn: aKey [

	^ ' ' join: ((aKey splitOn: Character space) allButLast: 2)
]

{ #category : 'describing' }
TOCollectorChange >> repair [

	^ 'Keep a strong reference, such as a variable that is read later, to each object that must live until the check. Or run the collector in the test, right before the check that expects an object to be gone.'
]

{ #category : 'accessing' }
TOCollectorChange >> selector [

	^ #collect:during:
]

{ #category : 'describing' }
TOCollectorChange >> sideEffects [

	^ 'The test takes longer. Weak references lose their objects earlier, and what waits for the end of an object is told earlier.'
]

{ #category : 'describing' }
TOCollectorChange >> title [

	^ 'the moment when the garbage collector runs'
]

{ #category : 'reducing' }
TOCollectorChange >> withKeys: keys [
	"Only the methods that have one of the steps need the blocks of the reflective layer."

	^ self class
		  value: value
		  source: source
		  steps: (';' join: keys)
		  names: (keys collect: [ :each | self methodIn: each ] as: OrderedCollection) removeDuplicates
]
