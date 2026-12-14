"
I test `CBPreferencesPresenter` without opening it: the folder field shows the library folder of the application, and accepting changes the folder only when another one was chosen or typed.
setUp opens an application on an empty folder of a memory file system, which replaces `CBLibrary current`; tearDown restores it.
"
Class {
	#name : 'CBPreferencesPresenterTest',
	#superclass : 'CBComixUITestCase',
	#instVars : [
		'root',
		'previousLibrary',
		'folderApp',
		'preferences'
	],
	#category : 'CBComix-UI-Tests-Tests',
	#package : 'CBComix-UI-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
CBPreferencesPresenterTest >> setUp [

	super setUp.
	root := FileSystem memory root.
	previousLibrary := CBLibrary current.
	CBLibrary current: library.
	folderApp := CBTestComixApplication onFolder: root / 'A'.
	preferences := CBPreferencesPresenter newApplication: folderApp
]

{ #category : 'running' }
CBPreferencesPresenterTest >> tearDown [

	CBLibrary current: previousLibrary.
	super tearDown
]

{ #category : 'tests' }
CBPreferencesPresenterTest >> testAcceptChosenFolder [

	preferences folderChosen: root / 'B'.
	self assert: preferences folderInput text equals: (root / 'B') fullName.
	preferences accept.
	self assert: folderApp libraryFolder equals: root / 'B'.
	self assert: (root / 'B' / 'BD.1.xml') exists
]

{ #category : 'tests' }
CBPreferencesPresenterTest >> testAcceptEmptyPathKeepsTheFolder [

	preferences folderInput text: '  '.
	preferences accept.
	self assert: folderApp libraryFolder equals: root / 'A'
]

{ #category : 'tests' }
CBPreferencesPresenterTest >> testAcceptTypedPath [

	preferences folderInput text: '/Users/me/BD'.
	self assert: preferences typedFolder equals: '/Users/me/BD' asFileReference
]

{ #category : 'tests' }
CBPreferencesPresenterTest >> testAcceptUnchangedKeepsTheFolder [

	preferences accept.
	self assert: folderApp libraryFolder equals: root / 'A'.
	self assert: (root / 'A') children size equals: 1
]

{ #category : 'tests' }
CBPreferencesPresenterTest >> testShowsTheLibraryFolder [

	self assert: preferences folderInput text equals: (root / 'A') fullName
]
