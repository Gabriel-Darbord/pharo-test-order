"
I change nothing, and note what a test asks the world for. The answer is a TOSight.

	TOWatch on: 'time' names: #(  )

`all` on my class side answers one of me for each thing that can be asked for. Two others need names: `method` notes which methods run around the test classes with these names, and `send` notes the sends of the methods with these names.
"
Class {
	#name : 'TOWatch',
	#superclass : 'TOChange',
	#category : 'TestOrder-Causes',
	#package : 'TestOrder',
	#tag : 'Causes'
}

{ #category : 'instance creation' }
TOWatch class >> all [
	"Answer the watches that tell what a test asks the world for."

	^ self sources collect: [ :each | self on: each names: #(  ) ]
]

{ #category : 'accessing' }
TOWatch class >> kind [

	^ 'watch'
]

{ #category : 'instance creation' }
TOWatch class >> on: aSource names: someNames [

	^ self
		  value: ''
		  source: aSource
		  steps: 'all'
		  names: someNames
]

{ #category : 'accessing' }
TOWatch class >> sources [
	"The two others need names: `method` and `send`."

	^ #( 'time' 'wait' 'folder' 'environment' 'name' 'port' 'random' 'zone' 'hash' )
]
