"
I test `CBComixApplication`: creating and removing albums with and without confirmation, unsubscribing, finding the latest BD.<number>.xml file and importing it.
Import tests use a memory file system; `testImportXMLFileReplacesLibrary` restores `CBLibrary current` after replacing it.
"
Class {
	#name : 'CBComixApplicationTest',
	#superclass : 'CBComixUITestCase',
	#category : 'CBComix-UI-Tests-Tests',
	#package : 'CBComix-UI-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
CBComixApplicationTest >> testCreateAlbumFromEditor [

	| editor album changes |
	changes := 0.
	app whenLibraryChangedDo: [ changes := changes + 1 ] for: self.
	editor := app newAlbumEditor.
	editor seriesField text: 'Gaston'.
	editor titleField text: 'Gala de gaffes'.
	album := app createAlbumFrom: editor.
	self assert: (library owns: album).
	self assert: album entryNumber equals: 6.
	self assert: album entryDate equals: Date today.
	self assert: (gaston albums includes: album).
	self assert: changes equals: 1
]

{ #category : 'tests' }
CBComixApplicationTest >> testDefaultLibraryIsCurrent [

	self assert: CBComixApplication new library identicalTo: CBLibrary current.
	self assert: app library identicalTo: library
]

{ #category : 'tests' }
CBComixApplicationTest >> testImportXMLFileDeclinedKeepsLibrary [

	app confirmAnswer: false.
	self deny: (app importXMLFile: FileSystem memory root / 'BD.1.xml').
	self assert: app library identicalTo: library
]

{ #category : 'tests' }
CBComixApplicationTest >> testImportXMLFileReplacesLibrary [

	| file previous lookup |
	previous := CBLibrary current.
	file := FileSystem memory root / 'BD.1.xml'.
	library exportXMLTo: file.
	lookup := CBLookupPresenter newApplication: app.
	[
		self assert: (app importXMLFile: file).
		self deny: app library identicalTo: library.
		self assert: CBLibrary current identicalTo: app library.
		self assert: app library owned size equals: 5.
		self assert: lookup countText equals: '5 / 5 albums' ] ensure: [ CBLibrary current: previous ]
]

{ #category : 'tests' }
CBComixApplicationTest >> testLatestXMLFileIn [

	| directory |
	directory := FileSystem memory root.
	#( 'BD.9.xml' 'BD.362.xml' 'BD.42.xml' 'BD.xml' 'notes.xml' ) do: [ :each |
		directory / each writeStreamDo: [ :stream | stream nextPutAll: '<x/>' ] ].
	self assert: (CBComixApplication latestXMLFileIn: directory) basename equals: 'BD.362.xml'
]

{ #category : 'tests' }
CBComixApplicationTest >> testLatestXMLFileInEmptyDirectory [

	self should: [ CBComixApplication latestXMLFileIn: FileSystem memory root ] raise: Error
]

{ #category : 'tests' }
CBComixApplicationTest >> testRemoveAlbumConfirmed [

	| changes |
	changes := 0.
	app whenLibraryChangedDo: [ changes := changes + 1 ] for: self.
	self assert: (app removeAlbum: gaston1).
	self deny: (library owns: gaston1).
	self assert: changes equals: 1.
	self assert: app messages size equals: 1.
	self assert: (library hasSeriesNamed: 'Gaston')
]

{ #category : 'tests' }
CBComixApplicationTest >> testRemoveAlbumDeclined [

	app confirmAnswer: false.
	self deny: (app removeAlbum: gaston1).
	self assert: (library owns: gaston1)
]

{ #category : 'tests' }
CBComixApplicationTest >> testUnsubscribe [

	| changes |
	changes := 0.
	app whenLibraryChangedDo: [ changes := changes + 1 ] for: self.
	app unsubscribe: self.
	app announceChange.
	self assert: changes equals: 0
]
