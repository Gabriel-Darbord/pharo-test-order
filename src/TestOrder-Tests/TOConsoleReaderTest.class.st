"
I test TOConsoleReader, on lines as the CI of Pharo prints them.
"
Class {
	#name : 'TOConsoleReaderTest',
	#superclass : 'TOModelTestCase',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'private' }
TOConsoleReaderTest >> console [
	"Two platforms run at the same time, and a small run comes first."

	^ String lf join:
		  #( '[unix] + ./pharo Pharo.image test --junit-xml-output --deprecations-as-errors --stage-name Tests-unix-64 (?!Iceberg).*'
		     '[unix] Beginning to run tests of Files-Tests with random seed 11'
		     '[unix] Running tests in 3 Packages' '[unix] Beginning to run tests of Kernel-Tests with random seed 22'
		     '[osx] Beginning to run tests of Kernel-Tests with random seed 33'
		     '[unix] Beginning to run tests of Zinc-Tests with random seed 22'
		     '[unix] 236 run, 236 passes' '[osx] Beginning to run tests of Zinc-Tests with random seed 33'
		     '[unix] Beginning to run tests of AST-Core-Tests with random seed 22'
		     '' )
]

{ #category : 'tests' }
TOConsoleReaderTest >> testChooseAnotherRun [

	| reader |
	reader := TOConsoleReader on: self console.
	reader seed: 33.
	self assert: reader packages equals: #( 'Kernel-Tests' 'Zinc-Tests' ).
	self should: [ reader seed: 44 ] raise: TOError
]

{ #category : 'tests' }
TOConsoleReaderTest >> testDeprecationsAsErrors [

	self assert: (TOConsoleReader on: self console) deprecationsAsErrors.
	self deny: (TOConsoleReader on: (self console copyReplaceAll: '--deprecations-as-errors' with: '')) deprecationsAsErrors
]

{ #category : 'tests' }
TOConsoleReaderTest >> testPackagesInTheirOrder [

	| reader |
	reader := TOConsoleReader on: self console.
	self assert: reader packages equals: #( 'Kernel-Tests' 'Zinc-Tests' 'AST-Core-Tests' ).
	self assert: reader seed equals: 22
]

{ #category : 'tests' }
TOConsoleReaderTest >> testSeedsOfAllTheRuns [

	self assert: (TOConsoleReader on: self console) seeds equals: #( 11 22 33 )
]

{ #category : 'tests' }
TOConsoleReaderTest >> testTextThatIsNoConsole [

	self should: [ TOConsoleReader on: 'Hello' ] raise: TOError
]
