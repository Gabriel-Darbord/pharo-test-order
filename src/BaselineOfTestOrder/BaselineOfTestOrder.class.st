"
I load TestOrder, which finds what makes an SUnit test fail: the tests that ran before it, or something around it that is not the same each time.

	Metacello new
		baseline: 'TestOrder';
		repository: 'github://Gabriel-Darbord/pharo-test-order:main/src';
		load

My groups are `Core`, the tool and its command line, `Planted`, tests that fail for a reason that is written down, `Tests`, the tests with the planted ones, and `default`, which is `Core`.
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
				package: 'TestOrder-Flaky';
				package: 'TestOrder-Tests' with: [ spec requires: #( 'TestOrder' 'TestOrder-Planted-Elsewhere' 'TestOrder-Flaky' ) ].
			spec
				group: 'Core' with: #( 'TestOrder' );
				group: 'Planted' with: #( 'TestOrder-Planted' 'TestOrder-Planted-Elsewhere' 'TestOrder-Flaky' );
				group: 'Tests' with: #( 'TestOrder-Tests' );
				group: 'default' with: #( 'Core' ) ]
]
