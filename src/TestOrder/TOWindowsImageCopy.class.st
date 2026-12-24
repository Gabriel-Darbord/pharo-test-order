"
I am a copy of an image on Windows. The program that makes me and guards the time is a script of PowerShell, which each Windows has.

	TOWindowsImageCopy new shellScript

The file of the sources is copied too: to make a link needs a right that most users do not have. My script stops the image when it finds a file named `stop` in my folder.
"
Class {
	#name : 'TOWindowsImageCopy',
	#superclass : 'TOImageCopy',
	#category : 'TestOrder-Replay',
	#package : 'TestOrder',
	#tag : 'Replay'
}

{ #category : 'running' }
TOWindowsImageCopy >> delete [
	"Windows does not delete a file that a program has open, and my script or a scanner for viruses can have one open for a moment more."

	| tries |
	tries := 0.
	[ super delete ] on: Error do: [ :error |
		tries := tries + 1.
		tries > 100 ifTrue: [ error pass ].
		(Delay forMilliseconds: 100) wait.
		error retry ]
]

{ #category : 'private' }
TOWindowsImageCopy >> quoted: aString [
	"PowerShell reads what is between two quotes as it is, so only a quote needs care: it is written twice."

	^ '''{1}''' format: { (aString copyReplaceAll: '''' with: '''''') }
]

{ #category : 'private' }
TOWindowsImageCopy >> shellScript [
	"The working directory of the script stays out of the folder, or the folder could not be deleted. PharoConsole.exe is the virtual machine that writes on the standard output. The property Handle is read because PowerShell forgets the exit code without it."

	^ '$ErrorActionPreference = ''Stop''
$code = 1
try {
	Copy-Item -LiteralPath $image -Destination "$folder\copy.image"
	Copy-Item -LiteralPath $changes -Destination "$folder\copy.changes"
	foreach ($each in ''copy.image'', ''copy.changes'') { (Get-Item -LiteralPath "$folder\$each").IsReadOnly = $false }
	Get-ChildItem -LiteralPath $origin -Filter *.sources | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $folder }
	if (Test-Path -LiteralPath "$origin\pharo.version") { Copy-Item -LiteralPath "$origin\pharo.version" -Destination $folder }
	$console = Join-Path (Split-Path -LiteralPath $vm) ''PharoConsole.exe''
	if (Test-Path -LiteralPath $console) { $vm = $console }
	$env:USERPROFILE = "$folder\home"
	$env:APPDATA = "$folder\home"
	$env:TEMP = "$folder\tmp"
	$env:TMP = "$folder\tmp"
	[void](New-Item -ItemType File "$folder\input.txt")
	$start = @{
		FilePath = $vm
		ArgumentList = ''--headless copy.image st --no-source script.st''
		WorkingDirectory = $folder
		RedirectStandardInput = "$folder\input.txt"
		RedirectStandardOutput = "$folder\output.txt"
		RedirectStandardError = "$folder\error.txt"
	}
	$process = Start-Process @start -NoNewWindow -PassThru
	[void]$process.Handle
	Set-Content -LiteralPath "$folder\pid" $process.Id
	$clock = [Diagnostics.Stopwatch]::StartNew()
	while (-not $process.WaitForExit(20)) {
		$late = $clock.Elapsed.TotalSeconds -ge [int]$limit
		if ($late) { [void](New-Item -Force -ItemType File "$folder\timeout") }
		if ($late -or (Test-Path -LiteralPath "$folder\stop")) {
			try { $process.Kill() } catch { }
			[void]$process.WaitForExit(10000)
		}
	}
	$code = $process.ExitCode
	$process.Dispose()
	$text = [IO.File]::ReadAllBytes("$folder\error.txt")
	$file = [IO.File]::Open("$folder\output.txt", ''Append'')
	$file.Write($text, 0, $text.Length)
	$file.Close()
} catch {
	[IO.File]::WriteAllText("$folder\output.txt", "$_")
}
Set-Content -LiteralPath "$folder\exit.tmp" $code
Move-Item -LiteralPath "$folder\exit.tmp" "$folder\exit"
'
]

{ #category : 'running' }
TOWindowsImageCopy >> startShellScriptWithLimit: seconds [
	"The first bytes tell PowerShell that the file is in UTF-8."

	folder / 'run.ps1' binaryWriteStreamDo: [ :stream |
		stream nextPutAll: #[ 16rEF 16rBB 16rBF ].
		stream nextPutAll: (String streamContents: [ :text | self writeShellScriptOn: text limit: seconds ]) utf8Encoded ].
	TOWindows current run:
		('powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "{1}"' format: { (folder / 'run.ps1') fullName })
]

{ #category : 'running' }
TOWindowsImageCopy >> stop [
	"The script looks for this file. A process number would not be safe here: Windows gives the number of a process that ended to another one soon."

	self isFinished ifFalse: [ (folder / 'stop') ensureCreateFile ].
	self waitUntilFinished
]

{ #category : 'private' }
TOWindowsImageCopy >> writeOpeningOn: aStream [
	"An image that was saved with a running server starts it again. Windows lets two programs listen to one port, so the copy would take calls that are meant for the image it comes from. The other systems refuse the port to the copy."

	aStream
		<<
			'Smalltalk globals at: #ZnServer ifPresent: [ :each | each managedServers copy do: [ :server | server stop ]. each managedServers removeAll ]!';
		lf
]

{ #category : 'private' }
TOWindowsImageCopy >> writeShellScriptOn: aStream limit: seconds [

	(self associationsForLimit: seconds) do: [ :each |
		(aStream << '$' << each key << ' = ')
			<< (self quoted: each value);
			lf ].
	aStream << self shellScript withUnixLineEndings
]
