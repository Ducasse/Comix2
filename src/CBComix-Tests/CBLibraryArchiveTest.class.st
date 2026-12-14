"
I test `CBLibraryArchive`: finding the latest BD.<number>.xml version of a folder, loading it, and saving one new version per session and day.
setUp works on a folder of a memory file system; the dates of the sessions are given explicitly.
"
Class {
	#name : 'CBLibraryArchiveTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'archive',
		'library'
	],
	#category : 'CBComix-Tests-ImportExport',
	#package : 'CBComix-Tests',
	#tag : 'ImportExport'
}

{ #category : 'running' }
CBLibraryArchiveTest >> setUp [

	super setUp.
	folder := FileSystem memory root / 'Comix'.
	archive := CBLibraryArchive on: folder.
	library := CBLibrary new.
	library addAlbum: (CBAlbum new
			 series: (library seriesNamed: 'Gaston');
			 number: 1;
			 title: 'Gare aux gaffes';
			 yourself)
]

{ #category : 'tests' }
CBLibraryArchiveTest >> testEmptyFolderHasNoLatestFile [

	self assert: archive latestFile isNil.
	self assert: archive latestNumber equals: 0.
	self assert: archive loadLatest isNil
]

{ #category : 'tests' }
CBLibraryArchiveTest >> testFirstSaveOfASessionWritesANewVersion [

	self write: 'BD.3.xml'.
	archive save: library on: (Date year: 2026 month: 12 day: 14).
	self assert: archive latestFile basename equals: 'BD.4.xml'.
	self assert: (folder / 'BD.3.xml') exists
]

{ #category : 'tests' }
CBLibraryArchiveTest >> testLatestFileHasTheLargestNumber [

	#( 'BD.9.xml' 'BD.362.xml' 'BD.42.xml' 'BD.xml' 'notes.xml' ) do: [ :each | self write: each ].
	self assert: archive latestFile basename equals: 'BD.362.xml'.
	self assert: archive latestNumber equals: 362
]

{ #category : 'tests' }
CBLibraryArchiveTest >> testLoadLatest [

	self write: 'BD.3.xml'.
	self assert: archive loadLatest owned size equals: 1
]

{ #category : 'tests' }
CBLibraryArchiveTest >> testNewSessionWritesANewVersionTheSameDay [

	| day |
	day := Date year: 2026 month: 12 day: 14.
	archive save: library on: day.
	(CBLibraryArchive on: folder) save: library on: day.
	self assert: archive latestFile basename equals: 'BD.2.xml'
]

{ #category : 'tests' }
CBLibraryArchiveTest >> testSaveCreatesTheFolder [

	archive save: library on: Date today.
	self assert: (folder / 'BD.1.xml') exists
]

{ #category : 'tests' }
CBLibraryArchiveTest >> testSaveOnANewDayWritesANewVersion [

	archive save: library on: (Date year: 2026 month: 12 day: 14).
	archive save: library on: (Date year: 2026 month: 12 day: 15).
	self
		assertCollection: ((folder filesMatching: 'BD.*.xml') collect: [ :each | each basename ] as: Set)
		hasSameElements: #( 'BD.1.xml' 'BD.2.xml' )
]

{ #category : 'tests' }
CBLibraryArchiveTest >> testSavesOfTheSameDayOverwriteTheSessionVersion [

	| day |
	day := Date year: 2026 month: 12 day: 14.
	archive save: library on: day.
	library addAlbum: (CBAlbum new
			 series: (library seriesNamed: 'Gaston');
			 number: 2;
			 yourself).
	archive save: library on: day.
	self assert: (folder filesMatching: 'BD.*.xml') size equals: 1.
	self assert: (CBLibrary fromXMLFile: archive latestFile) owned size equals: 2
]

{ #category : 'helpers' }
CBLibraryArchiveTest >> write: aBasename [

	folder ensureCreateDirectory.
	(CBXMLExporter on: library) writeTo: folder / aBasename
]
