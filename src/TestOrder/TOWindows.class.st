"
I am the few calls to Windows that TestOrder needs.

	TOWindows current run: 'powershell -NoProfile -File ""C:\work\run.ps1""'.
	TOWindows current workingDirectory

`run:` starts a program and does not wait for it. The function `system` of C, which TestOrder uses on the other systems, opens a window for each command on Windows, and this window takes the keyboard from the one who works there. A program that I start has no window.

`workingDirectory` is the folder where the user typed the command. Windows has no variable of the environment for it.
"
Class {
	#name : 'TOWindows',
	#superclass : 'Object',
	#category : 'TestOrder-Replay',
	#package : 'TestOrder',
	#tag : 'Replay'
}

{ #category : 'accessing' }
TOWindows class >> current [

	^ self new
]

{ #category : 'testing' }
TOWindows class >> isActive [

	^ OSPlatform current isWindows
]

{ #category : 'private' }
TOWindows >> close: aHandle [

	^ self ffiCall: #( int CloseHandle ( ulonglong aHandle ) )
]

{ #category : 'private' }
TOWindows >> createProcess: commandLine flags: flags startup: startup information: information [
	"The current directory, the environment and the rights are the ones of this image. No handle goes to the program: it must not hold a file or a socket of this image."

	^ self ffiCall:
		  #( int CreateProcessW ( void * 0 , void * commandLine , void * 0 , void * 0 , int 0 , uint32 flags , void * 0 ,
		     void * 0 , void * startup , void * information ) )
]

{ #category : 'private' }
TOWindows >> encoder [

	^ ZnCharacterEncoder newForEncoding: 'utf16le'
]

{ #category : 'accessing' }
TOWindows >> ffiLibraryName [

	^ 'kernel32.dll'
]

{ #category : 'private' }
TOWindows >> getDirectoryInto: aByteArray size: anInteger [

	^ self ffiCall: #( uint32 GetCurrentDirectoryW ( uint32 anInteger , void * aByteArray ) )
]

{ #category : 'running' }
TOWindows >> run: aCommandLine [
	"Start a program without a window, and do not wait for it. The first field of STARTUPINFOW is its size. PROCESS_INFORMATION begins with two handles, which I do not need. The flag is CREATE_NO_WINDOW."

	| startup information |
	startup := ByteArray new: 104.
	startup at: 1 put: 104.
	information := ByteArray new: 24.
	(self
		 createProcess: (self encoder encodeString: aCommandLine , (String with: Character null))
		 flags: 16r08000000
		 startup: startup
		 information: information) = 0 ifTrue: [ TOError signal: 'Windows did not start ' , aCommandLine ].
	#( 1 9 ) do: [ :each | self close: (information unsignedLongLongAt: each) ]
]

{ #category : 'accessing' }
TOWindows >> workingDirectory [

	| buffer size |
	buffer := ByteArray new: 65536.
	size := self getDirectoryInto: buffer size: buffer size // 2.
	^ self encoder decodeBytes: (buffer first: size * 2)
]
