"
I am one thing around a test that is not as usual: the end of a second, a file that another program wrote, a run of the garbage collector. My subclasses are the kinds of such things.

	TONextSecondChange value: '' source: 'time' steps: '3'

The class of a kind knows which changes to try for a test, from what the test asked for: see `candidatesFrom:`. I know what I change and in which words a report tells it: `title`, `description`, `howItHappens`, `sideEffects` and `repair`.
I do not make the change. A copy of the image does it, with the method of TOChangeScript that `selector` names. `fields` is all that this method gets of me.
Most kinds act at steps, which are things that the test does, such as each look at the clock. `source` says which things, and `steps` which of them, by their numbers. So the search can leave out the steps that are not needed.
A change must be something that can happen without me. Where I could disturb the test in another way too, such as by a wait, `control` answers a change that has only this other effect.
"
Class {
	#name : 'TOChange',
	#superclass : 'Object',
	#instVars : [
		'value',
		'steps',
		'names',
		'source'
	],
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOChange class >> candidatesFrom: aSight [
	"Answer the changes to try for a test that sees this. What the test does not see cannot decide."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
TOChange class >> kind [
	"Answer the word for TOChangeScript>>change:during:."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
TOChange class >> kinds [
	"The most particular ones come first: a pause of the whole image also passes the end of a second, so it comes last."

	^ {
		  TOCollectorChange.
		  TONextSecondChange.
		  TOFileClockChange.
		  TOSharedFileChange.
		  TOPortChange.
		  TONetworkChange.
		  TOHashChange.
		  TOClockDigitsChange.
		  TOMidnightChange.
		  TODateChange.
		  TOTimeZoneChange.
		  TOFolderOrderChange.
		  TOVariableChange.
		  TOSeedChange.
		  TOPauseChange }
]

{ #category : 'choosing' }
TOChange class >> quickCandidatesFrom: aSight [
	"Answer fewer of them, for many tests."

	^ self candidatesFrom: aSight
]

{ #category : 'instance creation' }
TOChange class >> value: aValue source: aSource steps: aString [

	^ self
		  value: aValue
		  source: aSource
		  steps: aString
		  names: #(  )
]

{ #category : 'instance creation' }
TOChange class >> value: aValue source: aSource steps: aString names: someNames [

	^ self new
		  setValue: aValue
		  source: aSource
		  steps: aString
		  names: someNames
]

{ #category : 'reducing' }
TOChange >> actsOn: aStep [

	^ true
]

{ #category : 'testing' }
TOChange >> canExplain: aResult [
	"Answer whether the test can end like this because of the thing that I am about, and not because of my work."

	^ true
]

{ #category : 'choosing' }
TOChange >> changesToConfirmIn: aSight [
	"I made a test fail in a quick look at many tests. Answer the changes to try when this test runs alone."

	^ { self }
]

{ #category : 'accessing' }
TOChange >> chosenStepsIn: aSight [
	"Answer the steps where I act."

	| all |
	all := aSight stepsOf: source.
	steps = 'all' ifTrue: [ ^ all select: [ :each | self actsOn: each ] ].
	^ all select: [ :each | steps substrings includes: each key ]
]

{ #category : 'reducing' }
TOChange >> control [
	"Answer a change that does the same except for the thing that I am about, or nil. When it gives the same failure, that thing does not decide."

	^ nil
]

{ #category : 'describing' }
TOChange >> description [
	"Answer what I change, as a sentence."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
TOChange >> fields [
	"Answer what TOChangeScript>>recordOf: reads."

	^ {
		  self kind.
		  value.
		  source.
		  steps } , names
]

{ #category : 'describing' }
TOChange >> howItHappens [
	"Answer how the same thing comes without me."

	^ self subclassResponsibility
]

{ #category : 'testing' }
TOChange >> isAboutSharedThing [
	"Answer whether I am about one thing that tests of different classes can use, such as a port."

	^ false
]

{ #category : 'testing' }
TOChange >> isControl [
	"Answer whether I have only the other effect of a change: see control."

	^ value = 'control'
]

{ #category : 'comparing' }
TOChange >> isSameKindAs: aChange [

	^ self class == aChange class
]

{ #category : 'reducing' }
TOChange >> keysIn: aSight [
	"Answer the steps that can be left out, or none when I am one thing that holds for the whole test."

	^ steps = 'all'
		  ifTrue: [ (aSight stepsOf: source) select: [ :each | self actsOn: each ] thenCollect: [ :each | each key ] ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'accessing' }
TOChange >> kind [

	^ self class kind
]

{ #category : 'accessing' }
TOChange >> lines [

	^ { self fields }
]

{ #category : 'reducing' }
TOChange >> mixesWhenReduced [
	"Answer whether the test can compare what I give at the chosen steps with what the world gives at the others. How that ends can be chance, also with my control."

	^ false
]

{ #category : 'accessing' }
TOChange >> names [

	^ names
]

{ #category : 'testing' }
TOChange >> needsOneImage [
	"Answer whether two copies that do it at the same time disturb each other."

	^ false
]

{ #category : 'printing' }
TOChange >> printOn: aStream [

	aStream << (' ' join: ({
			  self kind.
			  value.
			  source.
			  steps } reject: [ :each | each isEmpty ]))
]

{ #category : 'describing' }
TOChange >> repair [
	"Answer the usual repair for this kind."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
TOChange >> selector [
	"Answer the method of TOChangeScript that makes me."

	^ self subclassResponsibility
]

{ #category : 'initialization' }
TOChange >> setValue: aValue source: aSource steps: aString names: someNames [

	value := aValue asString.
	source := aSource.
	steps := aString asString.
	names := someNames asArray
]

{ #category : 'describing' }
TOChange >> sideEffects [
	"Answer what else I can disturb."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
TOChange >> source [
	"Answer which of the things that the test does are my steps: see TOChangeScript>>methodsOfSource:."

	^ source
]

{ #category : 'accessing' }
TOChange >> steps [

	^ steps
]

{ #category : 'describing' }
TOChange >> title [
	"Answer the cause in a few words."

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
TOChange >> value [

	^ value
]

{ #category : 'reducing' }
TOChange >> withKeys: keys [

	^ self class
		  value: value
		  source: source
		  steps: (' ' join: keys)
		  names: names
]

{ #category : 'reducing' }
TOChange >> withValue: aValue [

	^ self class
		  value: aValue
		  source: source
		  steps: steps
		  names: names
]
