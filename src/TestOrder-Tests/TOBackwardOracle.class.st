"
I am a TOModelOracle whose runs end in the reverse order, as runs in several images may.
"
Class {
	#name : 'TOBackwardOracle',
	#superclass : 'TOModelOracle',
	#category : 'TestOrder-Tests-Models',
	#package : 'TestOrder-Tests',
	#tag : 'Models'
}

{ #category : 'running' }
TOBackwardOracle >> run: orders do: aBlock while: aCondition [

	super
		run: orders asArray reversed
		do: [ :index :verdict | aBlock value: orders size - index + 1 value: verdict ]
		while: aCondition
]
