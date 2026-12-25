"
I am the code under test of the planted causes that are deep: a test sends one message to me, and what goes wrong is some calls away from it. Each thing that I do wrong has a twin that does it right.

	TOPlantedLibrary new remember: 'a name'

My faults are there on purpose. Do not repair them.
"
Class {
	#name : 'TOPlantedLibrary',
	#superclass : 'Object',
	#instVars : [
		'notes'
	],
	#category : 'TestOrder-Flaky',
	#package : 'TestOrder-Flaky'
}

{ #category : 'notes' }
TOPlantedLibrary >> addNote: anObject [

	notes := WeakArray with: anObject
]

{ #category : 'processes' }
TOPlantedLibrary >> answerWithin: milliseconds [
	"Answer nil when the worker needs too long."

	| answer semaphore |
	semaphore := Semaphore new.
	self work: [ :value |
			answer := value.
			semaphore signal ].
	semaphore waitTimeoutMilliseconds: milliseconds.
	^ answer
]

{ #category : 'collections' }
TOPlantedLibrary >> copyOf: aCollection shuffledBy: aRandom [

	^ aCollection copy shuffleBy: aRandom
]

{ #category : 'clock' }
TOPlantedLibrary >> date: aDay inYear: aYear [

	^ Date year: aYear day: (aDay max: 1)
]

{ #category : 'clock' }
TOPlantedLibrary >> dayAfter: aDate [
	"The day in the year is wrong after the last one."

	^ self date: aDate dayOfYear + 1 \\ (aDate daysInYear + 1) inYear: aDate year
]

{ #category : 'clock' }
TOPlantedLibrary >> dayOfUnixTime: seconds [

	^ self textOfDayOf: (DateAndTime fromUnixTime: seconds) asLocal
]

{ #category : 'files' }
TOPlantedLibrary >> export: names to: aFolder [
	"Answer how many files the folder has after that, and delete it."

	aFolder ensureCreateDirectory.
	^ [
	  names do: [ :each | self write: each in: aFolder ].
	  aFolder children size ] ensure: [ aFolder ensureDeleteAll ]
]

{ #category : 'network' }
TOPlantedLibrary >> firstBytesFrom: aHost [
	"I try a second time while I handle the first error, as many clients do."

	| open stream |
	open := [ SocketStream openConnectionToHostNamed: aHost port: 80 ].
	stream := open
		          on: NameLookupFailure
		          do: [ :error | open value ].
	^ [
		  stream
			  nextPutAll: 'HEAD / HTTP/1.0';
			  crlf;
			  nextPutAll: 'Host: ';
			  nextPutAll: aHost;
			  crlf;
			  crlf;
			  flush.
		  (stream next: 4) asString ] ensure: [ stream close ]
]

{ #category : 'files' }
TOPlantedLibrary >> foldersIn: aString [

	^ aString substrings: ':;'
]

{ #category : 'files' }
TOPlantedLibrary >> foldersToSearch [

	^ self foldersIn: (OSEnvironment current at: 'PLANTED_FOLDERS' ifAbsent: [ '' ])
]

{ #category : 'network' }
TOPlantedLibrary >> greetingThrough: aPort [
	"Send a text from one socket to another one."

	| server client accepted |
	server := Socket newTCP.
	client := Socket newTCP.
	^ [
	  server listenOn: aPort backlogSize: 5.
	  client connectTo: #[ 127 0 0 1 ] port: server localPort waitForConnectionFor: 3.
	  accepted := server waitForAcceptFor: 3.
	  client sendData: 'hello'.
	  accepted receiveData ] ensure: [
		  {
			  client.
			  accepted.
			  server } do: [ :each | each ifNotNil: [ each destroy ] ] ]
]

{ #category : 'network' }
TOPlantedLibrary >> hostOf: anAddress [

	^ anAddress asZnUrl host
]

{ #category : 'files' }
TOPlantedLibrary >> joinedContentsOf: aFolder [

	^ '' join: (aFolder allFiles collect: [ :each | each contents ])
]

{ #category : 'files' }
TOPlantedLibrary >> joinedFiles: names [

	| folder |
	folder := FileLocator temp asFileReference / UUID new asString.
	folder ensureCreateDirectory.
	^ [
	  names do: [ :each | self write: each in: folder ].
	  self joinedContentsOf: folder ] ensure: [ folder ensureDeleteAll ]
]

{ #category : 'clock' }
TOPlantedLibrary >> minutesIn: aDateAndTime [

	^ aDateAndTime asUTC asTime asSeconds // 60
]

{ #category : 'collections' }
TOPlantedLibrary >> namesOfGroups: names [
	"The keys are objects without a hash of their own."

	| groups |
	groups := Dictionary new.
	names do: [ :each | groups at: Object new put: each ].
	^ groups values asArray
]

{ #category : 'clock' }
TOPlantedLibrary >> newName [

	^ 'name-' , self readingOfClock printString
]

{ #category : 'clock' }
TOPlantedLibrary >> newNameAfter: anInteger [

	^ '-' join: {
			  self newName.
			  anInteger printString }
]

{ #category : 'clock' }
TOPlantedLibrary >> nextDayAfter: aDate [

	^ aDate addDays: 1
]

{ #category : 'notes' }
TOPlantedLibrary >> noteAt: anInteger [

	^ notes at: anInteger
]

{ #category : 'clock' }
TOPlantedLibrary >> readingOfClock [
	"The number takes some milliseconds, and the clock of this computer has gone on after them. Another clock can have longer steps. A wait would take longer than such a step on Windows."

	5000 factorial.
	^ Time microsecondClockValue
]

{ #category : 'notes' }
TOPlantedLibrary >> remember: aString [
	"Answer the note. When nobody holds it, it is gone after a run of the garbage collector."

	| note |
	note := ReadStream on: aString.
	self addNote: note.
	^ note
]

{ #category : 'files' }
TOPlantedLibrary >> secondsToNewFileIn: aFolder [
	"Write a file, and answer how much later than the clock its time is."

	| start name |
	name := UUID new asString.
	start := DateAndTime now asSeconds.
	self write: name in: aFolder.
	^ [ (aFolder / name) modificationTime asSeconds - start ] ensure: [ (aFolder / name) ensureDelete ]
]

{ #category : 'clock' }
TOPlantedLibrary >> secondsUntilDayAfter: aDateAndTime [

	^ (self startOfDayAfter: aDateAndTime asDate) asSeconds - aDateAndTime asSeconds
]

{ #category : 'clock' }
TOPlantedLibrary >> secondsUntilTomorrow [
	"The time and the date come from two looks at the clock."

	| now |
	now := DateAndTime now.
	^ (self startOfDayAfter: Date today) asSeconds - now asSeconds
]

{ #category : 'collections' }
TOPlantedLibrary >> shuffled: aCollection [

	^ self copyOf: aCollection shuffledBy: Random new
]

{ #category : 'clock' }
TOPlantedLibrary >> stampOf: aDateAndTime [

	^ aDateAndTime asTime print24
]

{ #category : 'clock' }
TOPlantedLibrary >> stampOfNewEntry [

	^ self stampOfNow
]

{ #category : 'clock' }
TOPlantedLibrary >> stampOfNow [

	^ self stampOf: DateAndTime now
]

{ #category : 'clock' }
TOPlantedLibrary >> startOfDayAfter: aDate [

	^ (aDate addDays: 1) asDateAndTime
]

{ #category : 'clock' }
TOPlantedLibrary >> textOfDayOf: aDateAndTime [

	^ aDateAndTime asDate printString
]

{ #category : 'notes' }
TOPlantedLibrary >> textOfNote: anInteger [

	^ (self noteAt: anInteger) contents
]

{ #category : 'processes' }
TOPlantedLibrary >> work: aBlock [

	[
	(Delay forMilliseconds: 20) wait.
	aBlock value: 42 ] fork
]

{ #category : 'files' }
TOPlantedLibrary >> write: aName in: aFolder [

	aFolder / aName writeStreamDo: [ :stream | stream << aName ]
]
