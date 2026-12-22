"
I am the subcommand `record`. I run the tests of packages in a copy of an image, and write the run in a file.

	pharo Tools.image testorder record --image Pharo.image --packages 'Kernel-Tests,Collections-.*' --run all.run
"
Class {
	#name : 'TORecordCommand',
	#superclass : 'TOCommand',
	#category : 'TestOrder-Use',
	#package : 'TestOrder',
	#tag : 'Use'
}

{ #category : 'specifications' }
TORecordCommand class >> specification [

	^ (self specificationNamed: #record)
		  description: 'Run the tests of packages in a copy of an image, and write their order and their results';
		  addFlagWithPositional: #packages
		  description: 'The names of the packages, with commas between them. A name can be a regular expression';
		  addFlagWithPositional: #seed description: 'The seed to give to the image';
		  addFlag: #'deprecations-as-errors' description: 'Treat deprecations as errors, as the CI of Pharo does since Pharo 14';
		  yourself
]

{ #category : 'execution' }
TORecordCommand >> run [

	| recorder run |
	recorder := TORecorder on: self replayer.
	recorder deprecationsAsErrors: (self hasFlag: #'deprecations-as-errors').
	(self number: #seed ifAbsent: [ nil ]) ifNotNil: [ :seed | recorder seed: seed ].
	self fileAt: #run.
	run := recorder runPackages: (($, split: (self option: #packages)) collect: [ :each | each trimBoth ]).
	self writeRun: run missing: recorder missing
]
