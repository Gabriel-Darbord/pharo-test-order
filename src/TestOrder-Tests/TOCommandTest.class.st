"
I test the command line in the image that runs me: I give the arguments to Clap, and read what the command prints, its exit status and its files.
"
Class {
	#name : 'TOCommandTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'context'
	],
	#category : 'TestOrder-Tests-Images',
	#package : 'TestOrder-Tests',
	#tag : 'Images'
}

{ #category : 'accessing' }
TOCommandTest class >> resources [

	^ { TOPlantedImage }
]

{ #category : 'accessing' }
TOCommandTest >> defaultTimeLimit [

	^ 30 minutes
]

{ #category : 'private' }
TOCommandTest >> failureText [
	"Clap prints this text on the error output when the image ends."

	^ context exitException messageText
]

{ #category : 'private' }
TOCommandTest >> imageOption [

	^ {
		  '--image'.
		  TOPlantedImage current imageFile fullName }
]

{ #category : 'private' }
TOCommandTest >> pathOf: aName [

	^ (folder / aName) fullName
]

{ #category : 'private' }
TOCommandTest >> printed [

	^ context stdio stdout contents utf8Decoded
]

{ #category : 'running' }
TOCommandTest >> setUp [

	super setUp.
	folder := FileLocator temp asFileReference / ('testorder-command-' , (UUID new asString first: 8)).
	folder ensureCreateDirectory
]

{ #category : 'private' }
TOCommandTest >> statusOf: arguments [
	"Answer the exit status."

	context := (ClapContext specification: TOCommand commandSpecification)
		           arguments: #( 'testorder' ) , arguments;
		           yourself.
	context execute.
	^ context exitStatus
]

{ #category : 'running' }
TOCommandTest >> tearDown [

	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
TOCommandTest >> testCause [

	| report |
	self
		assert: (self statusOf: {
					 'cause'.
					 '--test'.
					 'TOPlantedZoneTest>>testNear'.
					 '--workers'.
					 '4'.
					 '--repeat'.
					 '2'.
					 '--report'.
					 (self pathOf: 'report.md').
					 '--snippet'.
					 (self pathOf: 'snippet.st') } , self imageOption)
		equals: 0.
	report := (folder / 'report.md') contents lines.
	self assert: report first equals: '# `TOPlantedZoneTest>>#testNear` depends on the time zone'.
	self assertCollection: report includesAll: #( '## The time zone' '- Without a change, the test passed 2 of 2 times' ).
	self assert: ((folder / 'snippet.st') contents includesSubstring: 'TOPlantedZoneTest')
]

{ #category : 'tests' }
TOCommandTest >> testCauseNotFound [

	self
		assert: (self statusOf:
				 { 'cause'. '--test'. 'TOPlantedOneCulpritTest>>#testAddsNumbers'. '--workers'. '4'. '--repeat'. '2' } , self imageOption)
		equals: 1.
	self assert: self failureText equals: 'No cause was found'.
	self assert: (self printed includesSubstring: 'Nothing found.')
]

{ #category : 'tests' }
TOCommandTest >> testCauseOfATestWithParameters [
	"The name is the one that a report prints."

	self
		assert: (self statusOf: {
					 'cause'.
					 '--test'.
					 'TOPlantedParametrizedTest>>#testNumberIsSmall(#number->3)'.
					 '--workers'.
					 '4'.
					 '--repeat'.
					 '2'.
					 '--report'.
					 (self pathOf: 'report.md') } , self imageOption)
		equals: 1.
	self assert: self failureText equals: 'No cause was found'.
	self
		assert: (folder / 'report.md') contents lines first
		equals: '# `TOPlantedParametrizedTest>>#testNumberIsSmall(#number->3)` depends on nothing that was tried'
]

{ #category : 'tests' }
TOCommandTest >> testDetailsAreCheckedBeforeTheWork [
	"The file has the name that the report about a test would have."

	| notes |
	(folder / 'details') ensureCreateDirectory.
	notes := folder / 'details' / 'TOPlantedElsewhereTest-testJoinsStrings.md'.
	notes writeStreamDo: [ :stream | stream << 'my notes' ].
	self
		assert: (self statusOf: {
					 'shake'.
					 '--packages'.
					 'TestOrder-Planted-Elsewhere'.
					 '--details'.
					 (self pathOf: 'details') } , self imageOption)
		equals: 1.
	self assert: (self failureText includesSubstring: 'TestOrder did not write it').
	self deny: (self printed includesSubstring: 'Watching').
	self assert: notes contents equals: 'my notes'
]

{ #category : 'tests' }
TOCommandTest >> testErrorCleansUpBeforeTheExit [
	"The image quits at once, so the copies must be deleted before."

	| command |
	command := TOBrokenCommand new.
	command execute.
	self assert: command wasCleanAtExit
]

{ #category : 'tests' }
TOCommandTest >> testFileNamesOfTests [
	"Each test has its own file, also when only the parameters tell two tests apart, or nothing."

	| tests |
	tests := #( #( 'testOne' 'testOne' ) #( 'testOne' 'testOne(#thing->#date)' ) #( 'testOne' 'testOne(#thing->#variable)' )
	            #( 'testOne' 'testOne(#thing->''*/date?'')' ) #( 'TestOne' 'TestOne' ) #( 'with:' 'with:' ) ) collect: [ :each |
			         TOTest
				         builderName: 'A'
				         className: 'A'
				         selector: each first
				         index: 1
				         label: each second ].
	self
		assert: (TOShakeCommand new fileNamesOf: tests)
		equals: #( 'A-testOne' 'A-testOne-thing-date' 'A-testOne-thing-variable' 'A-testOne-thing-date-2' 'A-TestOne-2' 'A-with_' )
]

{ #category : 'tests' }
TOCommandTest >> testFilesThatCannotBeRead [
	"A file of the user that is not what it should be: a run that was cut, an image that is a text, a report that is none."

	folder / 'cut.run' writeStreamDo: [ :stream |
			stream << TORunFormat firstLine.
			stream
				lf;
				<< 'test'.
			stream
				tab;
				<< 'Foo' ].
	folder / 'text.image' writeStreamDo: [ :stream | stream << 'no image' ].
	folder / 'text.changes' writeStreamDo: [ :stream | stream << 'no changes' ].
	(folder / 'reports') ensureCreateDirectory.
	folder / 'reports' / 'A.xml' writeStreamDo: [ :stream | stream << 'no report' ].
	{
		({
			 'find'.
			 '--run'.
			 (self pathOf: 'cut.run') } , self imageOption).
		{
			'record'.
			'--packages'.
			'Kernel-Tests'.
			'--run'.
			(self pathOf: 'new.run').
			'--image'.
			(self pathOf: 'text.image') }.
		({
			 'import'.
			 '--reports'.
			 (self pathOf: 'reports').
			 '--run'.
			 (self pathOf: 'new.run') } , self imageOption) }
		with: #( 'Line 2 of the run cannot be read' 'stopped with the exit code' 'cannot be read: it has no testsuite' )
		do: [ :arguments :reason |
				self assert: (self statusOf: arguments) equals: 1.
				self assert: (self failureText includesSubstring: reason) ].
	self deny: (folder / 'new.run') exists
]

{ #category : 'tests' }
TOCommandTest >> testFind [

	| report |
	self writeRunOf: #( 'TOPlantedOneCulpritTest>>#testAddsNumbers' 'TOPlantedOneCulpritTest>>#testLeavesMark'
		   'TOPlantedOneCulpritTest>>#testNeedsNoMark' ).
	self
		assert: (self statusOf: {
					 'find'.
					 '--run'.
					 (self pathOf: 'planted.run').
					 '--victim'.
					 'TOPlantedOneCulpritTest>>testNeedsNoMark'.
					 '--workers'.
					 '4'.
					 '--repeat'.
					 '2'.
					 '--report'.
					 (self pathOf: 'report.md').
					 '--snippet'.
					 (self pathOf: 'snippet.st') } , self imageOption)
		equals: 0.
	report := (folder / 'report.md') contents lines.
	self assert: report first equals: '# `TOPlantedOneCulpritTest>>#testNeedsNoMark` fails after other tests'.
	self assertCollection: report includesAll: #( 'The victim fails when `TOPlantedOneCulpritTest>>#testLeavesMark` runs before it.'
		   'This decides. When only this is undone, right before the victim, the victim passed 2 of 2 times:'
		   '- The variable TOPlantedOneCulpritTest>>Mark: the value "nil" became "''left by a test''"' ).
	self assert: ((folder / 'snippet.st') contents includesSubstring: 'testLeavesMark')
]

{ #category : 'tests' }
TOCommandTest >> testFindNothing [
	"The status tells a script that no list was found."

	self writeRunOf: #( 'TOPlantedOneCulpritTest>>#testAddsNumbers' 'TOPlantedOneCulpritTest>>#testNeedsNoMark' ).
	self
		assert: (self statusOf: {
					 'find'.
					 '--run'.
					 (self pathOf: 'planted.run').
					 '--victim'.
					 'TOPlantedOneCulpritTest>>#testNeedsNoMark' } , self imageOption)
		equals: 1.
	self assert: (self printed includesSubstring: 'did not fail again').
	self assert: self failureText equals: 'No list of tests was found'
]

{ #category : 'tests' }
TOCommandTest >> testFindWithoutVictim [

	self writeRunOf: #( 'TOPlantedOneCulpritTest>>#testAddsNumbers' ).
	self
		assert: (self statusOf: {
					 'find'.
					 '--run'.
					 (self pathOf: 'planted.run') } , self imageOption)
		equals: 1.
	self assert: self failureText equals: 'The run has no failure. Name the test to explain with --victim'
]

{ #category : 'tests' }
TOCommandTest >> testHelp [

	self assert: (self statusOf: #(  )) equals: 0.
	#( 'record' 'import' 'find' 'cause' 'shake' ) do: [ :each | self assert: (self printed includesSubstring: each) ].
	self assert: (self statusOf: #( 'find' '--help' )) equals: 0.
	self assert: (self printed includesSubstring: '--victim')
]

{ #category : 'tests' }
TOCommandTest >> testImageIsNotReplaced [
	"Every option that names a file to write."

	| image size |
	image := self imageOption second.
	size := image asFileReference size.
	self writeRunOf: #( 'TOPlantedOneCulpritTest>>#testLeavesMark' 'TOPlantedOneCulpritTest>>#testNeedsNoMark' ).
	{
		{
			'record'.
			'--packages'.
			'TestOrder-Planted-Elsewhere'.
			'--run'.
			image }.
		{
			'find'.
			'--run'.
			(self pathOf: 'planted.run').
			'--victim'.
			'TOPlantedOneCulpritTest>>#testNeedsNoMark'.
			'--report'.
			image }.
		{
			'find'.
			'--run'.
			(self pathOf: 'planted.run').
			'--victim'.
			'TOPlantedOneCulpritTest>>#testNeedsNoMark'.
			'--snippet'.
			image } } do: [ :arguments |
			self assert: (self statusOf: arguments , self imageOption) equals: 1.
			self assert: (self failureText beginsWith: image , ' has the name of a file that belongs to an image').
			self assert: image asFileReference size equals: size ]
]

{ #category : 'tests' }
TOCommandTest >> testImport [

	folder / 'console.txt' writeStreamDo: [ :stream |
			stream << '[unix] Beginning to run tests of TestOrder-Planted-Elsewhere with random seed 5'.
			stream lf ].
	self
		assert: (self statusOf: {
					 'import'.
					 '--console'.
					 (self pathOf: 'console.txt').
					 '--run'.
					 (self pathOf: 'build.run') } , self imageOption)
		equals: 0.
	self assert: (TORun readFrom: folder / 'build.run') order suites first seed equals: 5
]

{ #category : 'tests' }
TOCommandTest >> testMissingFile [

	self assert: (self statusOf: #( 'find' '--run' 'no-such.run' )) equals: 1.
	self assert: (self failureText includesSubstring: 'There is no file ').
	self assert: (self failureText includesSubstring: 'no-such.run')
]

{ #category : 'tests' }
TOCommandTest >> testMissingOption [

	self assert: (self statusOf: #( 'record' '--packages' 'Kernel-Tests' )) equals: 1.
	self assert: self failureText equals: 'The option --image is missing'
]

{ #category : 'tests' }
TOCommandTest >> testNumbersThatAreTooSmall [
	"Without a run there is nothing to report, so no file is written."

	self writeRunOf: #( 'TOPlantedOneCulpritTest>>#testLeavesMark' 'TOPlantedOneCulpritTest>>#testNeedsNoMark' ).
	#( '--repeat' '--workers' '--limit' ) do: [ :option |
			self
				assert: (self statusOf: {
							 'find'.
							 '--run'.
							 (self pathOf: 'planted.run').
							 '--victim'.
							 'TOPlantedOneCulpritTest>>#testNeedsNoMark'.
							 option.
							 '0'.
							 '--report'.
							 (self pathOf: 'report.md') } , self imageOption)
				equals: 1.
			self assert: (self failureText includesSubstring: 'least').
			self deny: (folder / 'report.md') exists ]
]

{ #category : 'tests' }
TOCommandTest >> testOptionThatNeedsANumber [

	self assert: (self statusOf: #( 'record' '--limit' 'soon' ) , self imageOption) equals: 1.
	self assert: self failureText equals: 'The option --limit needs a number, not soon'
]

{ #category : 'tests' }
TOCommandTest >> testPackagesThatAreNoExpression [

	self
		assert: (self statusOf: {
					 'record'.
					 '--packages'.
					 'Kernel-(Tests'.
					 '--run'.
					 (self pathOf: 'all.run') } , self imageOption)
		equals: 1.
	self assert: (self failureText beginsWith: 'The image could not list its tests')
]

{ #category : 'tests' }
TOCommandTest >> testRecord [

	| run |
	self
		assert: (self statusOf: {
					 'record'.
					 '--packages'.
					 'TestOrder-Planted-Elsewhere, No-Such-Tests'.
					 '--run'.
					 (self pathOf: 'all.run') } , self imageOption)
		equals: 0.
	run := TORun readFrom: folder / 'all.run'.
	self assert: run order size equals: 3.
	self assert: (self printed includesSubstring: '3 tests in 1 suites')
]

{ #category : 'tests' }
TOCommandTest >> testRecordNothing [
	"No package has this name."

	self
		assert: (self statusOf: {
					 'record'.
					 '--packages'.
					 'No-Such-Tests'.
					 '--run'.
					 (self pathOf: 'all.run') } , self imageOption)
		equals: 1.
	self assert: (self failureText includesSubstring: 'The run has no test').
	self assert: (self printed includesSubstring: 'No-Such-Tests')
]

{ #category : 'tests' }
TOCommandTest >> testRecordThatIsStopped [
	"The planted packages have a test that hangs. The run is written, but a script must see that it is not complete."

	| run |
	self
		assert: (self statusOf: {
					 'record'.
					 '--packages'.
					 'TestOrder-Planted'.
					 '--limit'.
					 '10'.
					 '--run'.
					 (self pathOf: 'all.run') } , self imageOption)
		equals: 1.
	self assert: (self failureText beginsWith: 'The run did not come to its end').
	self assert: (self failureText includesSubstring: 'TOPlantedHangingTest>>#testHangs').
	run := TORun readFrom: folder / 'all.run'.
	self assert: run isInterrupted.
	self assert: run order victim name equals: 'TOPlantedHangingTest>>#testHangs'
]

{ #category : 'tests' }
TOCommandTest >> testReportAndSnippetInOneFile [

	self writeRunOf: #( 'TOPlantedOneCulpritTest>>#testLeavesMark' 'TOPlantedOneCulpritTest>>#testNeedsNoMark' ).
	self
		assert: (self statusOf: {
					 'find'.
					 '--run'.
					 (self pathOf: 'planted.run').
					 '--victim'.
					 'TOPlantedOneCulpritTest>>#testNeedsNoMark'.
					 '--report'.
					 (self pathOf: 'both.txt').
					 '--snippet'.
					 (self pathOf: 'both.txt') } , self imageOption)
		equals: 1.
	self assert: self failureText equals: 'The report and the snippet need two files'.
	self deny: (folder / 'both.txt') exists
]

{ #category : 'tests' }
TOCommandTest >> testRunIsNotReplacedByTheReport [

	self writeRunOf: #( 'TOPlantedOneCulpritTest>>#testLeavesMark' 'TOPlantedOneCulpritTest>>#testNeedsNoMark' ).
	self
		assert: (self statusOf: {
					 'find'.
					 '--run'.
					 (self pathOf: 'planted.run').
					 '--victim'.
					 'TOPlantedOneCulpritTest>>#testNeedsNoMark'.
					 '--report'.
					 (self pathOf: 'planted.run') } , self imageOption)
		equals: 1.
	self assert: (TORun readFrom: folder / 'planted.run') order size equals: 2
]

{ #category : 'tests' }
TOCommandTest >> testShake [

	| report |
	self
		assert: (self statusOf: {
					 'shake'.
					 '--packages'.
					 'TestOrder-Planted-Elsewhere'.
					 '--workers'.
					 '4'.
					 '--report'.
					 (self pathOf: 'report.md') } , self imageOption)
		equals: 0.
	report := (folder / 'report.md') contents lines.
	self
		assertCollection: report
		includesAll: #( '# Tests that depend on what is around them' 'Of 3 tests, 0 fail when one thing around them changes.' )
]

{ #category : 'tests' }
TOCommandTest >> testShakeWithoutWhat [

	self assert: (self statusOf: #( 'shake' '--packages' 'Kernel-Tests' '--without' 'port, moon' ) , self imageOption) equals: 1.
	self assert: self failureText equals: 'The option --without does not know moon'
]

{ #category : 'tests' }
TOCommandTest >> testSnippetThatDoesNotFail [
	"The list is right, so the report is written. The snippet would tell the user something wrong."

	self writeRunOf: #( 'TOPlantedReplayTest>>#testLeavesMark' 'TOPlantedReplayTest>>#testNeedsNoMarkInAReplay' ).
	self
		assert: (self statusOf: {
					 'find'.
					 '--run'.
					 (self pathOf: 'planted.run').
					 '--victim'.
					 'TOPlantedReplayTest>>#testNeedsNoMarkInAReplay'.
					 '--repeat'.
					 '1'.
					 '--report'.
					 (self pathOf: 'report.md').
					 '--snippet'.
					 (self pathOf: 'snippet.st') } , self imageOption)
		equals: 1.
	self assert: (self failureText beginsWith: 'The snippet was not written').
	self assert: ((folder / 'report.md') contents includesSubstring: 'where the victim did not fail in the same way').
	self deny: (folder / 'snippet.st') exists
]

{ #category : 'private' }
TOCommandTest >> writeRunOf: names [

	(TORun order: (TOOrder suites: { (TOPlantedImage current suite: 'Planted' of: names) })) writeTo: folder / 'planted.run'
]
