"
I load TestOrder, which finds the earlier tests that make an SUnit test fail.

	Metacello new
		baseline: 'TestOrder';
		repository: 'github://Gabriel-Darbord/pharo-test-order:main/src';
		load

My groups are `Core`, the tool and its command line, `Planted`, failures whose culprits are written down, which only the tests use, `Tests`, the tests with the planted failures, and `default`, which is `Core`.
"
Class {
	#name : 'BaselineOfTestOrder',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfTestOrder',
	#package : 'BaselineOfTestOrder'
}

{ #category : 'baselines' }
BaselineOfTestOrder >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'TestOrder';
				package: 'TestOrder-Planted';
				package: 'TestOrder-Planted-Elsewhere' with: [ spec requires: #( 'TestOrder-Planted' ) ];
				package: 'TestOrder-Tests' with: [ spec requires: #( 'TestOrder' 'TestOrder-Planted-Elsewhere' ) ].
			spec
				group: 'Core' with: #( 'TestOrder' );
				group: 'Planted' with: #( 'TestOrder-Planted' 'TestOrder-Planted-Elsewhere' );
				group: 'Tests' with: #( 'TestOrder-Tests' );
				group: 'default' with: #( 'Core' ) ]
]
