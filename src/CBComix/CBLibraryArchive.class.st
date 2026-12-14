"
I keep the versions of a library in a folder, as BD.<number>.xml files in the XML format of `CBXMLExporter`.

`loadLatest` reads the version with the largest number. `save:on:` writes a library in the version of the current session: the first save of a session, or the first one on a new day, takes the next number; the following saves of the same day overwrite that version.

## Examples

```
CBLibraryArchive instanceSample
```

## Design Rationale

- One version per session and day keeps a history to go back to without writing a file at each change. A new session (a new archive, e.g. after restarting the image) starts a new version even on the same day, so the versions of two sessions are never mixed.
- Reading never writes: an old file, such as one in the historical format, is only rewritten as a new version.
- The file names follow the historical BD.<number>.xml files, so an existing folder of versions can be used as is.

## Usage

`CBComixApplication>>setFolder:` creates me on the library folder of the application, `CBComixApplication>>loadLibrary` loads the latest version and `CBComixApplication>>saveLibrary` saves after each change. `CBComixApplication class>>latestXMLFileIn:` also uses me to find the latest file of a folder.

I remember the file and the date of my session: keep the same archive for a whole session.

## Invariants and Assumptions

- Only files named BD.<number>.xml with a number greater than 0 are versions; other files of the folder are ignored.
- The folder is created by the first save.
"
Class {
	#name : 'CBLibraryArchive',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'sessionFile',
		'sessionDate'
	],
	#category : 'CBComix-ImportExport',
	#package : 'CBComix',
	#tag : 'ImportExport'
}

{ #category : 'instances' }
CBLibraryArchive class >> instanceSample [
	"An archive on the folder /Users/me/BD. Building it reads and writes nothing"

	<sampleInstance>
	^ self on: '/Users/me/BD' asFileReference
]

{ #category : 'accessing' }
CBLibraryArchive class >> numberOfFile: aFileReference [
	"Answer 362 for BD.362.xml, 0 when the name is not BD.<number>.xml"

	| middle |
	middle := aFileReference basename.
	((middle beginsWith: 'BD.') and: [ middle endsWith: '.xml' ]) ifFalse: [ ^ 0 ].
	middle := middle copyFrom: 4 to: middle size - 4.
	^ (middle isNotEmpty and: [ middle allSatisfy: [ :each | each isDigit ] ])
		  ifTrue: [ middle asNumber ]
		  ifFalse: [ 0 ]
]

{ #category : 'instance creation' }
CBLibraryArchive class >> on: aFolder [

	^ self new
		  setFolder: aFolder;
		  yourself
]

{ #category : 'saving' }
CBLibraryArchive >> fileToSaveOn: aDate [
	"Answer the file of my session for aDate: the first save of a session or of a new day takes the next number"

	(sessionFile isNotNil and: [ sessionDate = aDate ]) ifTrue: [ ^ sessionFile ].
	sessionDate := aDate.
	^ sessionFile := folder / ('BD.{1}.xml' format: { (self latestNumber + 1) })
]

{ #category : 'accessing' }
CBLibraryArchive >> files [
	"Answer the versions of the library in my folder, the BD.<number>.xml files, by number"

	folder exists ifFalse: [ ^ #(  ) ].
	^ ((folder filesMatching: 'BD.*.xml') select: [ :each | (self class numberOfFile: each) > 0 ]) asArray sorted:
		  [ :each | self class numberOfFile: each ] ascending
]

{ #category : 'accessing' }
CBLibraryArchive >> folder [

	^ folder
]

{ #category : 'accessing' }
CBLibraryArchive >> latestFile [
	"Answer the version with the largest number, nil when my folder holds none"

	^ self files ifEmpty: [ nil ] ifNotEmpty: [ :files | files last ]
]

{ #category : 'accessing' }
CBLibraryArchive >> latestNumber [

	^ self latestFile ifNil: [ 0 ] ifNotNil: [ :file | self class numberOfFile: file ]
]

{ #category : 'loading' }
CBLibraryArchive >> loadLatest [
	"Answer the library read from the latest version, nil when there is none. Reading never writes"

	^ self latestFile ifNotNil: [ :file | CBLibrary fromXMLFile: file ]
]

{ #category : 'saving' }
CBLibraryArchive >> save: aLibrary on: aDate [
	"Write aLibrary in the version of my session for aDate"

	| file |
	folder ensureCreateDirectory.
	file := self fileToSaveOn: aDate.
	(CBXMLExporter on: aLibrary) writeTo: file.
	^ file
]

{ #category : 'initialization' }
CBLibraryArchive >> setFolder: aFolder [

	folder := aFolder
]
