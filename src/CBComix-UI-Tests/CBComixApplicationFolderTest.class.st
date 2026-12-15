"
I test how `CBComixApplication` keeps its library in a folder of versions (`CBLibraryArchive`): loading the latest version, saving after each change, changing the folder, and remembering the folder in a preferences file.
Folders and preferences files are in a memory file system. setUp saves `CBLibrary current`, which opening a folder replaces, and tearDown restores it.
"
Class {
	#name : 'CBComixApplicationFolderTest',
	#superclass : 'CBComixUITestCase',
	#instVars : [
		'root',
		'previousLibrary'
	],
	#category : 'CBComix-UI-Tests-Tests',
	#package : 'CBComix-UI-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
CBComixApplicationFolderTest >> setUp [

	super setUp.
	root := FileSystem memory root.
	previousLibrary := CBLibrary current
]

{ #category : 'running' }
CBComixApplicationFolderTest >> tearDown [

	CBLibrary current: previousLibrary.
	super tearDown
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testApplicationWithoutFolderSavesNothing [

	app removeAlbum: gaston1.
	self assert: app libraryFolder isNil.
	self assertEmpty: root children
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testChangeSavesANewVersion [

	| folderApp |
	self write: library in: root / 'Comix' as: 'BD.5.xml'.
	folderApp := CBTestComixApplication onFolder: root / 'Comix'.
	folderApp removeAlbum: folderApp library owned albums first.
	self assert: (CBLibrary fromXMLFile: root / 'Comix' / 'BD.6.xml') owned size equals: 4.
	self assert: (CBLibrary fromXMLFile: root / 'Comix' / 'BD.5.xml') owned size equals: 5
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testChangingTheFolderLoadsItsLatestVersion [

	| folderApp refreshed |
	CBLibrary current: CBLibrary new.
	folderApp := CBTestComixApplication onFolder: root / 'A'.
	self write: library in: root / 'B' as: 'BD.2.xml'.
	refreshed := false.
	folderApp whenLibraryChangedDo: [ refreshed := true ] for: self.
	folderApp libraryFolder: root / 'B'.
	self assert: folderApp libraryFolder equals: root / 'B'.
	self assert: folderApp library owned size equals: 5.
	self assert: refreshed.
	self assert: (root / 'B') children size equals: 1
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testDefaultLibraryFolderAndPreferencesFile [

	self assert: CBComixApplication defaultLibraryFolder equals: (FileLocator documents / 'Comix') asFileReference.
	self
		assert: CBComixApplication defaultPreferencesFile
		equals: (FileLocator preferences / 'Comix' / 'preferences.ston') asFileReference
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testEmptyFolderKeepsAndSavesTheCurrentLibrary [

	| folderApp |
	CBLibrary current: library.
	folderApp := CBTestComixApplication onFolder: root / 'Comix'.
	self assert: folderApp library identicalTo: library.
	self assert: (root / 'Comix' / 'BD.1.xml') exists
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testImportStartsInTheLibraryFolder [

	| folderApp |
	self write: library in: root / 'Comix' as: 'BD.5.xml'.
	folderApp := CBTestComixApplication onFolder: root / 'Comix'.
	self assert: folderApp importFolder equals: root / 'Comix'
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testImportWithoutFolderStartsInTheImageDirectory [

	self assert: app importFolder equals: FileLocator imageDirectory asFileReference
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testLastSavedTimeIsTheTimeOfTheLatestVersion [

	| folderApp |
	self write: library in: root / 'Comix' as: 'BD.5.xml'.
	folderApp := CBTestComixApplication onFolder: root / 'Comix'.
	self assert: folderApp lastSavedTime equals: (root / 'Comix' / 'BD.5.xml') modificationTime.
	folderApp save.
	self assert: folderApp lastSavedTime equals: (root / 'Comix' / 'BD.6.xml') modificationTime
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testLastSavedTimeWithoutFolder [

	self assert: app lastSavedTime isNil
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testLibraryFolderInMissingOrInvalidPreferences [

	| preferences |
	preferences := root / 'preferences.ston'.
	self assert: (CBComixApplication libraryFolderIn: preferences) equals: CBComixApplication defaultLibraryFolder.
	preferences writeStreamDo: [ :stream | stream nextPutAll: '{ ''libraryFolder'' : 42 }' ].
	self assert: (CBComixApplication libraryFolderIn: preferences) equals: CBComixApplication defaultLibraryFolder
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testLibraryFolderInUnreadablePreferences [

	| preferences |
	preferences := root / 'preferences.ston'.
	preferences writeStreamDo: [ :stream | stream nextPutAll: 'not STON {' ].
	self assert: (CBComixApplication libraryFolderIn: preferences) equals: CBComixApplication defaultLibraryFolder
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testOpeningLoadsTheLatestVersionWithoutWriting [

	| folderApp |
	self write: library in: root / 'Comix' as: 'BD.5.xml'.
	folderApp := CBTestComixApplication onFolder: root / 'Comix'.
	self assert: folderApp library owned size equals: 5.
	self assert: CBLibrary current identicalTo: folderApp library.
	self assert: (root / 'Comix') children size equals: 1
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testPreferencesFileRemembersTheFolder [

	| preferences folderApp |
	preferences := root / 'prefs' / 'preferences.ston'.
	CBLibrary current: library.
	folderApp := CBTestComixApplication onFolder: root / 'A'.
	folderApp preferencesFile: preferences.
	folderApp libraryFolder: root / 'B'.
	self assert: (CBComixApplication libraryFolderIn: preferences) fullName equals: (root / 'B') fullName
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testSaveWithoutFolderTellsToChooseOne [

	app save.
	self assertEmpty: root children.
	self assert: app messages last equals: 'The library has no folder: choose one in Preferences.'
]

{ #category : 'tests' }
CBComixApplicationFolderTest >> testSaveWritesTheSessionVersionAndTellsWhere [

	| folderApp |
	self write: library in: root / 'Comix' as: 'BD.5.xml'.
	folderApp := CBTestComixApplication onFolder: root / 'Comix'.
	folderApp save.
	self assert: (CBLibrary fromXMLFile: root / 'Comix' / 'BD.6.xml') owned size equals: 5.
	self assert: folderApp messages last equals: 'Library saved in BD.6.xml'
]

{ #category : 'helpers' }
CBComixApplicationFolderTest >> write: aLibrary in: aFolder as: aBasename [

	aFolder ensureCreateDirectory.
	(CBXMLExporter on: aLibrary) writeTo: aFolder / aBasename
]
