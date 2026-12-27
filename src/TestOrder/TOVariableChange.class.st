"
I hide an environment variable from the test.

	TOVariableChange value: 'LANG' source: 'environment' steps: 'all'
"
Class {
	#name : 'TOVariableChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOVariableChange class >> candidatesFrom: aSight [
	"Leave out the names that every computer has. The names of the folder for temporary files are mine: see TOChangeScript>>makePlaceForTemporaryFiles."

	^ ((aSight detailsOf: 'environment') copyWithoutAll: self namesOfEveryComputer) collect: [ :each |
		  self value: each source: 'environment' steps: 'all' ]
]

{ #category : 'accessing' }
TOVariableChange class >> kind [

	^ 'variable'
]

{ #category : 'accessing' }
TOVariableChange class >> namesOfEveryComputer [

	^ #( 'TMPDIR' 'TMP' 'TEMP' 'PATH' 'Path' 'HOME' 'USERPROFILE' 'APPDATA' 'LOCALAPPDATA' 'ProgramData' 'SystemRoot' 'SystemDrive'
	     'windir' 'ComSpec' )
]

{ #category : 'choosing' }
TOVariableChange class >> quickCandidatesFrom: aSight [

	^ (self candidatesFrom: aSight) in: [ :all | all first: (4 min: all size) ]
]

{ #category : 'reducing' }
TOVariableChange >> actsOn: aStep [

	^ aStep detail = value
]

{ #category : 'describing' }
TOVariableChange >> description [

	^ 'The environment has no variable `{1}`.' format: { value }
]

{ #category : 'describing' }
TOVariableChange >> howItHappens [

	^ 'Another computer, another user or a server does not set this variable.'
]

{ #category : 'testing' }
TOVariableChange >> isAboutSharedThing [

	^ true
]

{ #category : 'reducing' }
TOVariableChange >> keysIn: aSight [

	^ #(  )
]

{ #category : 'describing' }
TOVariableChange >> repair [

	^ 'Give the code a value in the test, or set the variable for the test and put it back after.'
]

{ #category : 'accessing' }
TOVariableChange >> selector [

	^ #hideVariable:during:
]

{ #category : 'describing' }
TOVariableChange >> sideEffects [

	^ 'Code outside of the test that reads the variable does not find it either.'
]

{ #category : 'describing' }
TOVariableChange >> title [

	^ 'an environment variable'
]
