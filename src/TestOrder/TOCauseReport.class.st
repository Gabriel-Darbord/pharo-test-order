"
I write what a TOCauseSearch found, as a short text in Markdown.

	(TOCauseReport on: aCauseSearch) contents

For each cause I say how often the test failed with it and without it, where it acts, how it comes without this tool, what the change can disturb, the usual repair, and the code that makes the test fail. When there is no cause, I list what was tried, and say how to go on.
"
Class {
	#name : 'TOCauseReport',
	#superclass : 'TOMarkdownReport',
	#instVars : [
		'search'
	],
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'instance creation' }
TOCauseReport class >> on: aCauseSearch [

	^ self new
		  search: aCauseSearch;
		  yourself
]

{ #category : 'writing' }
TOCauseReport >> answer [

	search status = #broken ifTrue: [ ^ 'The runs did not come to the end of the test: ' , self reasonOfBreak ].
	search causes ifEmpty: [ ^ self answerWhenNotFound ].
	^ ' ' join: (search causes collect: [ :each | self answerFor: each ])
]

{ #category : 'writing' }
TOCauseReport >> answerFor: aCause [

	aCause passing ifNotNil: [ :passing |
			^ 'The test depends on {1}. It always fails here. {2} With this, it {3}.' format: {
					  aCause change title.
					  passing description.
					  aCause passingTally } ].
	^ 'The test {1} on {2}. {3} With this, it {4}. Without it, it {5}.' format: {
			  (aCause result isFailure
				   ifTrue: [ 'depends' ]
				   ifFalse: [ 'always fails here, and depends' ]).
			  aCause change title.
			  aCause change description.
			  aCause tally.
			  (aCause control isNil & aCause comparison isNotNil
				   ifTrue: [ aCause comparison ]
				   ifFalse: [ search baseline ]) }
]

{ #category : 'writing' }
TOCauseReport >> answerWhenNotFound [

	^ search baseline isStable
		  ifTrue: [
			  'Nothing found. The test gave the same result each time, also when one of the things below was changed. This does not prove that it is stable: it can depend on something else, or on two things at once.' ]
		  ifFalse: [
			  'Nothing found. The test does not always give the same result, but none of the things below decides. When nothing around the test decides, its processes most often do.' ]
]

{ #category : 'writing' }
TOCauseReport >> paragraph: aTitle text: aString [

	stream lf.
	self line: ('**{1}.** {2}' format: {
				 aTitle.
				 aString })
]

{ #category : 'writing' }
TOCauseReport >> reasonOfBreak [

	^ search lastLog isDone
		  ifTrue: [ search baseline ifNil: [ 'no reason is known' ] ifNotNil: [ :tally | tally firstBroken reason ] ]
		  ifFalse: [ search lastLog reasonOfBreak ]
]

{ #category : 'writing' }
TOCauseReport >> search: aCauseSearch [

	search := aCauseSearch
]

{ #category : 'writing' }
TOCauseReport >> shortenedPlace: texts [
	"The calls of blocks tell nothing, and those that start a process neither. Of the others, the outer ones are those of the test and of the code that it tests, and the last one says what the system was asked for."

	| all |
	all := (texts reject: [ :each |
		        each isEmpty or: [
			        #( 'BlockClosure>>' 'FullBlockClosure>>' 'Process>>#on:do:' ) anySatisfy: [ :start | each beginsWith: start ] ] ])
		       reversed.
	all size <= 7 ifTrue: [ ^ all collect: [ :each | self code: each ] ].
	^ ((all first: 5) collect: [ :each | self code: each ]) , { ('and {1} more calls' format: { (all size - 6) }) }
	  , { (self code: all last) }
]

{ #category : 'writing' }
TOCauseReport >> textOfBroken: changes [
	"The search divides such a change until it knows the step: see TOCauseSearch>>tryPartsOf:in:. The step of the garbage collector has the name of the method and the number of the send in it."

	| steps |
	steps := changes last steps.
	^ String streamContents: [ :text |
			  text << '. With ' << changes size asString << ', the run did not come to its end in time'.
			  (changes size = 1 or: [ steps = 'all' or: [ steps includes: $; ] ]) ifFalse: [
				  text << ', the last time with a change at the step ' << (self code: steps) ] ]
]

{ #category : 'writing' }
TOCauseReport >> textOfComparison: aCause [
	"The baseline has fewer runs than the comparison."

	^ 'In as many runs {1}, the test {2}' format: {
			  (aCause control ifNil: [ 'without a change' ] ifNotNil: [ 'with the other change' ]).
			  aCause comparison }
]

{ #category : 'writing' }
TOCauseReport >> textOfTrial: aTrial [

	^ String streamContents: [ :text |
			  text << aTrial changeTitle capitalized << ': ' << aTrial changes size asString << (aTrial changes size = 1
				   ifTrue: [ ' change' ]
				   ifFalse: [ ' changes' ]).
			  aTrial hits
				  ifEmpty: [ text << ', and the test ended as it does without them' ]
				  ifNotEmpty: [ :hits | text << ', and the test ended in another way with ' << hits size asString << ' of them' ].
			  aTrial disturbing ifNotEmpty: [ :disturbing |
					  text << '. This is no answer, because the same happens with this, which has nothing to do with ' << aTrial changeTitle
					  << ': ' << (disturbing first control description copyWithoutAll: '.') ].
			  aTrial broken ifNotEmpty: [ :broken | text << (self textOfBroken: broken) ].
			  aTrial others ifNotEmpty: [ :others |
					  text << '. Some of them led to another failure: '.
					  others do: [ :each | text << (self textOf: each) ] separatedBy: [ text << '; ' ] ] ]
]

{ #category : 'writing' }
TOCauseReport >> textOfUnstable: aCause [

	| text |
	text := '{1} The test {2}' format: {
			        aCause change description.
			        aCause tally }.
	^ aCause comparison ifNil: [ text ] ifNotNil: [
			  '{1}. {2}' format: {
					  text.
					  (self textOfComparison: aCause) } ]
]

{ #category : 'writing' }
TOCauseReport >> title [

	search status = #broken ifTrue: [ ^ 'was not reached' ].
	search causes ifEmpty: [ ^ 'depends on nothing that was tried' ].
	search causes size = 1 ifFalse: [ ^ 'depends on {1} things' format: { search causes size } ].
	^ 'depends on ' , search causes first change title
]

{ #category : 'writing' }
TOCauseReport >> writeAnswer [

	self section: 'Answer'.
	self line: self answer
]

{ #category : 'writing' }
TOCauseReport >> writeCause: aCause [

	| change |
	change := aCause change.
	self section: change title capitalized.
	aCause result isFailure ifTrue: [
			self item: 'Failure: ' , (self textOf: aCause result).
			aCause result assertion ifNotEmpty: [ :assertion | self item: 'Assertion: ' , (self code: assertion) ] ].
	(search expected isNotNil and: [ (aCause isSameResultAs: search expected) not ]) ifTrue: [
		self item: 'This is another failure than the one that was to explain' ].
	self item: ('{1} The test {2}' format: {
				 change description.
				 aCause tally }).
	aCause passing ifNotNil: [ :passing |
			self item: ('{1} The test {2}' format: {
						 passing description.
						 aCause passingTally }) ].
	aCause control ifNotNil: [ :control |
			self item: ('To compare: {1} The test {2}' format: {
						 control description.
						 aCause controlTally }) ].
	aCause comparison ifNotNil: [ self item: 'To exclude chance: ' , (self textOfComparison: aCause) ].
	self item: ('{1} of the {2} changes of this kind that were tried gave this result' format: {
				 aCause hits.
				 aCause tried }).
	self writePlacesOf: aCause.
	self paragraph: 'How it happens' text: change howItHappens.
	self paragraph: 'What else the change can disturb' text: change sideEffects.
	self paragraph: 'The usual repair' text: change repair.
	self writeSnippetOf: aCause
]

{ #category : 'writing' }
TOCauseReport >> writeNextSteps [

	search status = #broken ifTrue: [ ^ self ].
	self section: 'How to go on'.
	self line:
		'**Processes.** The order in which processes run is not tried here. [Interleavings](https://github.com/Gabriel-Darbord/pharo-interleavings) runs a test under many of these orders, and shows the one that makes it fail. Load it, and then run the test:'.
	stream lf.
	self line: '```smalltalk'.
	self line: 'Metacello new'.
	self line: '	baseline: ''Interleavings'';'.
	self line: '	repository: ''github://Gabriel-Darbord/pharo-interleavings:main/src'';'.
	self line: '	load.'.
	self line: '```'.
	stream lf.
	self line: '```smalltalk'.
	self line: ('({1} selector: {2}) runCaseInterleaved.' format: {
				 search victim className.
				 search victim selector asSymbol printString }).
	self line: '```'.
	stream lf.
	self line:
		'**Earlier tests.** When the test fails only in a run with others, record this run with `testorder record` or `testorder import`, and give it to `testorder find`.'
]

{ #category : 'writing' }
TOCauseReport >> writeOn: aStream [

	stream := aStream.
	self writeTitle.
	self writeRun.
	self writeAnswer.
	search causes do: [ :each | self writeCause: each ].
	self writeUnstable.
	self writeTrials.
	search causes ifEmpty: [ self writeNextSteps ]
]

{ #category : 'writing' }
TOCauseReport >> writePlacesOf: aCause [
	"Each place starts at the statement of the test and goes down to the method where the change acts. The code of a resource runs before the test, so a place in it starts there: see TOChangeScript>>framesOfStepFrom:in:."

	aCause places ifEmpty: [ ^ self ].
	stream lf.
	self line:
		'**Where.** The change acts here, from the statement of the test, or of a resource that it uses, down to the innermost call:'.
	aCause places do: [ :each |
			stream lf.
			(self shortenedPlace: each) do: [ :text | self item: text ] ]
]

{ #category : 'writing' }
TOCauseReport >> writeRun [

	| log |
	log := search lastLog.
	log imageVersion ifNotEmpty: [ :text | self item: 'Image: ' , text ].
	log vmVersion ifNotEmpty: [ :text | self item: 'Virtual machine: ' , text ].
	search order size > 1 ifTrue: [ self item: ('Before it, {1} other tests ran each time' format: { (search order size - 1) }) ].
	search baseline ifNotNil: [ :tally | self item: 'Without a change, the test ' , tally printString ].
	self item: ('{1} runs in all, each in a fresh copy of the image' format: { search count })
]

{ #category : 'writing' }
TOCauseReport >> writeSnippetOf: aCause [

	| decides |
	decides := search snippetDecides: aCause.
	stream lf.
	self line:
		('**Reproduce it.** This code needs only SUnit and the test. In fresh copies of the image, the test {1}{2}.' format: {
				 aCause snippetTally.
				 (decides
					  ifTrue: [ '' ]
					  ifFalse: [ ', so this code does not decide each time' ]) }).
	stream lf.
	self line: '```smalltalk'.
	stream << (search snippetOf: aCause) source.
	self line: '```'
]

{ #category : 'writing' }
TOCauseReport >> writeTitle [
	"See TOMarkdownReport class>>outputAt:."

	self line: ('# {1} {2}' format: {
				 (self code: search victim name).
				 self title }).
	stream lf.
	self line: self class thirdLine.
	stream lf
]

{ #category : 'writing' }
TOCauseReport >> writeTrials [
	"What the test does not ask for cannot decide, so it was not changed."

	| others |
	search status = #broken ifTrue: [ ^ self ].
	self section: 'What was tried'.
	search trials do: [ :each | self item: (self textOfTrial: each) ].
	others := search changeClasses reject: [ :each | search trials anySatisfy: [ :trial | trial changeClass = each ] ].
	others ifEmpty: [ ^ self ].
	stream lf.
	self line: ('The test does not use these, so they were not changed: {1}.' format:
			 { ('; ' join: (others collect: [ :each | each basicNew title ])) })
]

{ #category : 'writing' }
TOCauseReport >> writeUnstable [
	"A cause that chance can explain too is one of them: see TOCauseSearch>>isMoreThanChance:."

	search unstable ifEmpty: [ ^ self ].
	self section: 'Changes that do not decide each time'.
	self line:
		'With these, the test ended in another way at least once. But it did not do so each time, or it fails so often without them that this can be by chance:'.
	stream lf.
	search unstable do: [ :each | self item: (self textOfUnstable: each) ]
]
