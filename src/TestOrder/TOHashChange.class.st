"
I choose which identity hashes the objects of the test get. They decide in which order a set or a dictionary holds objects that have no hash of their own.

	TOHashChange value: '915953408 196162304' source: '' steps: 'all'

The virtual machine gives the hashes from a ring of numbers. My value is two of them that follow each other: the test starts right after them. So the order is the same in each run.
"
Class {
	#name : 'TOHashChange',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'choosing' }
TOHashChange class >> candidatesFrom: aSight [
	"A test that has no set sees this too: the collection can be in the code that it runs."

	^ (aSight detailsOf: 'hash') collect: [ :each | self value: each source: '' steps: 'all' ]
]

{ #category : 'accessing' }
TOHashChange class >> kind [

	^ 'hash'
]

{ #category : 'choosing' }
TOHashChange class >> quickCandidatesFrom: aSight [

	| all |
	all := self candidatesFrom: aSight.
	^ all first: (3 min: all size)
]

{ #category : 'describing' }
TOHashChange >> description [

	^ 'The identity hashes of new objects go on after {1}, in the ring of numbers that the virtual machine uses.' format: { value substrings last }
]

{ #category : 'describing' }
TOHashChange >> howItHappens [

	^ 'The virtual machine gives identity hashes one after the other. So they depend on all that ran before, and are not the same in two runs.'
]

{ #category : 'describing' }
TOHashChange >> repair [

	^ 'Compare without the order, with `assertCollection:hasSameElements:`, or sort before the check. In the code, use an ordered collection, or `OrderPreservingDictionary`, when the order matters.'
]

{ #category : 'accessing' }
TOHashChange >> selector [

	^ #useUpHashes:during:
]

{ #category : 'describing' }
TOHashChange >> sideEffects [

	^ 'All objects that the test makes get other identity hashes, also the ones that have nothing to do with the check.'
]

{ #category : 'describing' }
TOHashChange >> title [

	^ 'the order of the elements in a set or a dictionary'
]
