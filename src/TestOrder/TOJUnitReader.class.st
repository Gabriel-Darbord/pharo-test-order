"
I read the reports that a run of Pharo's command line wrote with `--junit-xml-output`: one file for each package, which lists its tests in the order in which they ran, with their results.

	reader := TOJUnitReader readFrom: 'reports' asFileReference.
	reader testsOf: 'Collections-Tests'

I read only what these reports hold: elements `testsuite`, `testcase`, `failure`, `error` and `skipped`, and their attributes. A report has the names of the tests as text, so an image must still say which test each name means: see TORecorder.

The reports tell the class of an exception, but not the statement of the test that failed.
"
Class {
	#name : 'TOJUnitReader',
	#superclass : 'Object',
	#instVars : [
		'suites'
	],
	#category : 'TestOrder-Record',
	#package : 'TestOrder',
	#tag : 'Record'
}

{ #category : 'instance creation' }
TOJUnitReader class >> readFrom: aFileReference [

	^ self new
		  readFolder: aFileReference;
		  yourself
]

{ #category : 'testing' }
TOJUnitReader >> hasReportOf: aSuiteName [

	^ suites includesKey: aSuiteName
]

{ #category : 'initialization' }
TOJUnitReader >> initialize [

	super initialize.
	suites := OrderedDictionary new
]

{ #category : 'reading' }
TOJUnitReader >> readAttributesOn: aStream names: required [
	"A value can hold a >, so the end of the element is the first > outside the quotes."

	| attributes |
	attributes := Dictionary new.
	[
		aStream skipSeparators.
		aStream atEnd or: [ '>/' includes: aStream peek ] ] whileFalse: [
			| key quote |
			key := (aStream upTo: $=) trimBoth.
			quote := aStream next.
			(quote isNotNil and: [ '"''' includes: quote ]) ifFalse: [ TOError signal: ('the attribute {1} has no quotes' format: { key }) ].
			attributes at: key put: (self textFrom: (aStream upTo: quote)) ].
	aStream atEnd ifTrue: [ TOError signal: 'it ends inside an element' ].
	required do: [ :each | attributes at: each ifAbsent: [ TOError signal: ('an element has no attribute {1}' format: { each }) ] ].
	^ attributes
]

{ #category : 'reading' }
TOJUnitReader >> readFile: aFileReference [
	"A file that was cut, or that is something else, must not give a part of an order without a word."

	[ self readReport: aFileReference contents readStream ]
		on: TOError , ZnCharacterEncodingError
		do: [ :error |
				TOError signal: ('The report {1} cannot be read: {2}' format: {
							 aFileReference fullName.
							 error messageText }) ]
]

{ #category : 'reading' }
TOJUnitReader >> readFolder: aFileReference [

	| files |
	aFileReference isDirectory ifFalse: [ TOError signal: 'There is no folder ' , aFileReference fullName ].
	files := aFileReference files select: [ :each | each extension = 'xml' ].
	files do: [ :each | self readFile: each ].
	suites ifEmpty: [ TOError signal: 'There is no report of a run in ' , aFileReference fullName ]
]

{ #category : 'reading' }
TOJUnitReader >> readNameOn: aStream [
	"The name of the end of an element begins with a slash."

	^ String streamContents: [ :name |
			  (aStream peekFor: $/) ifTrue: [ name nextPut: $/ ].
			  [ aStream atEnd or: [ aStream peek isSeparator or: [ '>/' includes: aStream peek ] ] ] whileFalse: [
				  name nextPut: aStream next ] ]
]

{ #category : 'reading' }
TOJUnitReader >> readReport: aStream [
	"Each testsuite must have its end, also one without tests: the file can be cut before the first test."

	| tests open |
	tests := nil.
	open := 0.
	[
		aStream skipTo: $<.
		aStream atEnd ] whileFalse: [
			| name |
			name := self readNameOn: aStream.
			name = '/testsuite' ifTrue: [ open := open - 1 ].
			name = 'testsuite' ifTrue: [
					tests := self readSuiteOn: aStream.
					aStream peek = $/ ifFalse: [ open := open + 1 ] ].
			name = 'testcase' ifTrue: [
					tests ifNil: [ TOError signal: 'it has a testcase outside of a testsuite' ].
					tests add: {
							(self readAttributesOn: aStream names: #( 'classname' 'name' )).
							(TOResult outcome: 'passed') } ].
			(#( 'failure' 'error' 'skipped' ) includes: name) ifTrue: [
					tests isEmptyOrNil ifTrue: [ TOError signal: ('it has a {1} outside of a testcase' format: { name }) ].
					tests last at: 2 put: (self resultFor: name attributes: (self readAttributesOn: aStream names: #(  ))) ] ].
	tests ifNil: [ TOError signal: 'it has no testsuite' ].
	open > 0 ifTrue: [ TOError signal: 'it ends before the end of its testsuite' ]
]

{ #category : 'reading' }
TOJUnitReader >> readSuiteOn: aStream [
	"Answer the collection for the tests of the suite."

	| attributes tests |
	attributes := self readAttributesOn: aStream names: #( 'name' ).
	tests := OrderedCollection new.
	suites at: (attributes at: 'name') put: {
			attributes.
			tests }.
	^ tests
]

{ #category : 'reading' }
TOJUnitReader >> resultFor: aName attributes: attributes [

	aName = 'skipped' ifTrue: [ ^ TOResult outcome: 'skipped' ].
	^ TOResult
		  outcome: (aName = 'failure'
				   ifTrue: [ 'failed' ]
				   ifFalse: [ 'error' ])
		  exceptionName: (attributes at: 'type' ifAbsent: [ '' ])
		  assertion: ''
		  messageText: (attributes at: 'message' ifAbsent: [ '' ])
]

{ #category : 'accessing' }
TOJUnitReader >> seedOf: aSuiteName [

	^ (suites at: aSuiteName ifAbsent: [ ^ nil ]) first at: 'seed' ifPresent: [ :text | text asInteger ] ifAbsent: [ nil ]
]

{ #category : 'accessing' }
TOJUnitReader >> suiteNames [
	"The files have no order, but each says at what time of the day its suite began. A run that goes on after midnight needs the order of its console."

	^ suites keys asArray sort: [ :a :b | (self timeOf: a) <= (self timeOf: b) ]
]

{ #category : 'accessing' }
TOJUnitReader >> testsOf: aSuiteName [
	"Answer the name of the class, the name of the test and the result of each test, in their order."

	^ (suites at: aSuiteName ifAbsent: [ ^ #(  ) ]) second collect: [ :each |
			  {
				  ((each first at: 'classname') splitOn: $.) last.
				  (each first at: 'name').
				  each second } ]
]

{ #category : 'reading' }
TOJUnitReader >> textFrom: aString [
	"Replace the entities. &amp; is the last one, because its text can look like another entity."

	| text |
	(aString includes: $&) ifFalse: [ ^ aString ].
	text := aString.
	#( '&lt;' '<' '&gt;' '>' '&quot;' '"' '&apos;' '''' '&#39;' '''' '&#10;' ' ' '&#13;' ' ' '&amp;' '&' ) pairsDo: [
		:entity
		:character | text := text copyReplaceAll: entity with: character ].
	^ text
]

{ #category : 'reading' }
TOJUnitReader >> timeOf: aSuiteName [

	| text |
	text := (suites at: aSuiteName) first at: 'timestamp' ifAbsent: [ '' ].
	^ [ Time readFrom: text readStream ]
		  on: Error
		  do: [ :error |
				  TOError signal:
					  ('The report of {1} does not say at what time it began, so its place among the others is not known. The console of the build tells the order'
						   format: { aSuiteName }) ]
]
