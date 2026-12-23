"
I test TOJUnitReader, on reports as the command line of Pharo writes them, in a file system in memory.
"
Class {
	#name : 'TOJUnitReaderTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TOJUnitReaderTest >> firstReport [

	^ '<?xml version="1.0" encoding="UTF-8"?>
<testsuite name="Z-Tests" tests="2" timestamp="6:12:38.5 pm" seed="22"  failures="1" errors="0" time="9.615">
	<testcase classname="Unix64.Tests-unix-64.Z.Tests.ZTest" name="testOne" time="0.0">
	</testcase>
	<testcase classname="Unix64.Tests-unix-64.Z.Tests.ZTest" name="testTwo" time="0.0">
		<failure type="TestFailure" message="Got &quot;a &gt; b&quot; &amp;lt; c">ZTest&gt;&gt;testTwo
		</failure>
	</testcase>
</testsuite>'
]

{ #category : 'private' }
TOJUnitReaderTest >> folder [
	"The names of the files do not give the order."

	| folder |
	folder := FileSystem memory / 'reports'.
	folder ensureCreateDirectory.
	folder / 'Tests-A-Tests-Test.xml' writeStreamDo: [ :stream | stream << self secondReport ].
	folder / 'Tests-Z-Tests-Test.xml' writeStreamDo: [ :stream | stream << self firstReport ].
	folder / 'notes.txt' writeStreamDo: [ :stream | stream << 'no report' ].
	^ folder
]

{ #category : 'private' }
TOJUnitReaderTest >> secondReport [

	^ '<?xml version="1.0" encoding="UTF-8"?>
<testsuite name="A-Tests" tests="2" timestamp="6:13:02 pm" failures="0" errors="1" time="1">
	<testcase classname="Unix64.Tests-unix-64.A.Tests.ATest" name="testSkipped" time="0.0"><skipped/></testcase>
	<testcase classname="Unix64.Tests-unix-64.A.Tests.ATest" name="testBroken" time="0.0">
		<error type="ZeroDivide" message=""></error>
	</testcase>
</testsuite>'
]

{ #category : 'tests' }
TOJUnitReaderTest >> testFolderWithoutReports [

	| folder |
	folder := FileSystem memory / 'empty'.
	self should: [ TOJUnitReader readFrom: folder ] raise: TOError.
	folder ensureCreateDirectory.
	self should: [ TOJUnitReader readFrom: folder ] raise: TOError
]

{ #category : 'tests' }
TOJUnitReaderTest >> testReportCutBeforeItsFirstTest [
	"The package must not disappear from the run without a word, also when the other reports are complete."

	| folder |
	folder := self folder.
	folder / 'Tests-Cut.xml' writeStreamDo: [ :stream | stream << (String lf join: (self firstReport lines first: 2)) ].
	self
		should: [ TOJUnitReader readFrom: folder ]
		raise: TOError
		whoseDescriptionIncludes: 'Tests-Cut.xml cannot be read: it ends before the end of its testsuite'
		description: 'The report was cut'
]

{ #category : 'tests' }
TOJUnitReaderTest >> testReportWithoutItsTime [
	"The time gives the order of the packages when there is no console."

	| reader |
	reader := TOJUnitReader new.
	#( 'A' 'B' ) do: [ :each | reader readReport: ('<testsuite name="{1}"></testsuite>' format: { each }) readStream ].
	self assert: (reader hasReportOf: 'A').
	self
		should: [ reader suiteNames ]
		raise: TOError
		whoseDescriptionIncludes: 'at what time it began'
		description: 'No time'
]

{ #category : 'tests' }
TOJUnitReaderTest >> testReportsThatCannotBeRead [

	| folder file |
	folder := FileSystem memory / 'reports'.
	folder ensureCreateDirectory.
	file := folder / 'cut.xml'.
	#( 'hello' 'it has no testsuite' '<testsuite tests="1">' 'no attribute name' '<testsuite name="A"><testcase name="testOne"'
	   'inside an element' '<testsuite name=A>' 'the attribute name has no quotes' '<testcase name="testOne" classname="A">'
	   'outside of a testsuite' '<testsuite name="A"><failure type="X">' 'outside of a testcase' '<testsuite name="A"><testcase name="testOne" classname="A">'
	   'before the end of its testsuite' ) pairsDo: [ :text :reason |
			file ensureDelete.
			file writeStreamDo: [ :stream | stream << text ].
			self
				should: [ TOJUnitReader readFrom: folder ]
				raise: TOError
				whoseDescriptionIncludes: reason
				description: text ]
]

{ #category : 'tests' }
TOJUnitReaderTest >> testReportsWithoutTests [

	| reader |
	reader := TOJUnitReader new.
	#( '<testsuite name="{1}" tests="0"></testsuite>' '<testsuite name="{1}" tests="0"/>' ) with: #( 'A' 'B' ) do: [ :text :name |
			reader readReport: (text format: { name }) readStream.
			self assert: (reader hasReportOf: name).
			self assertEmpty: (reader testsOf: name) ]
]

{ #category : 'tests' }
TOJUnitReaderTest >> testResults [

	| reader results |
	reader := TOJUnitReader readFrom: self folder.
	results := (reader testsOf: 'Z-Tests') , (reader testsOf: 'A-Tests') collect: [ :each | each third ].
	self assert: (results collect: [ :each | each outcome ] as: Array) equals: #( 'passed' 'failed' 'skipped' 'error' ).
	self assert: results second exceptionName equals: 'TestFailure'.
	self assert: results second messageText equals: 'Got "a > b" &lt; c'
]

{ #category : 'tests' }
TOJUnitReaderTest >> testSeed [

	| reader |
	reader := TOJUnitReader readFrom: self folder.
	self assert: (reader seedOf: 'Z-Tests') equals: 22.
	self assert: (reader seedOf: 'A-Tests') isNil
]

{ #category : 'tests' }
TOJUnitReaderTest >> testSuitesByTheirTime [

	self assert: (TOJUnitReader readFrom: self folder) suiteNames equals: #( 'Z-Tests' 'A-Tests' )
]

{ #category : 'tests' }
TOJUnitReaderTest >> testTestsInTheirOrder [

	| reader tests |
	reader := TOJUnitReader readFrom: self folder.
	tests := reader testsOf: 'Z-Tests'.
	self assert: (tests collect: [ :each | each first ] as: Array) equals: #( 'ZTest' 'ZTest' ).
	self assert: (tests collect: [ :each | each second ] as: Array) equals: #( 'testOne' 'testTwo' ).
	self assertEmpty: (reader testsOf: 'Other-Tests')
]
