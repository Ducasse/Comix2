"
I test `CBLauncherPresenter` without opening it nor the tools: its buttons, the application messages they send, and the library summary it shows. Opening the tools is covered by the tests of the tools.
"
Class {
	#name : 'CBLauncherPresenterTest',
	#superclass : 'CBComixUITestCase',
	#instVars : [
		'launcher'
	],
	#category : 'CBComix-UI-Tests-Tests',
	#package : 'CBComix-UI-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
CBLauncherPresenterTest >> setUp [

	super setUp.
	launcher := CBLauncherPresenter newApplication: app
]

{ #category : 'tests' }
CBLauncherPresenterTest >> testButtonLabels [

	self
		assert: (launcher buttons collect: [ :each | each label asString ] as: Array)
		equals: #( 'Albums' 'Series' 'New album' 'Authors' 'Import XML' 'Save' 'Preferences' )
]

{ #category : 'tests' }
CBLauncherPresenterTest >> testCommandsOpenTheTools [

	self
		assert: (launcher class commands collect: [ :each | each second ] as: Array)
		equals: #( #openLookup #openSeries #openNewAlbumEditor #openAuthors #chooseXMLFileToImport #save #openPreferences )
]

{ #category : 'tests' }
CBLauncherPresenterTest >> testEveryCommandIsUnderstoodByTheApplication [

	launcher class commands do: [ :each | self assert: (app class canUnderstand: each second) description: each second ]
]

{ #category : 'tests' }
CBLauncherPresenterTest >> testSavedTimeText [

	self
		assert: (CBLauncherPresenter savedTimeText: (DateAndTime
					  year: 2026
					  month: 12
					  day: 5
					  hour: 9
					  minute: 7
					  second: 30))
		equals: 'saved 5 December 2026 09:07'
]

{ #category : 'tests' }
CBLauncherPresenterTest >> testSummaryRefreshesWhenTheLibraryChanges [

	app removeAlbum: gaston1.
	self assert: launcher summaryText equals: '4 albums, 2 series — library not saved'
]

{ #category : 'tests' }
CBLauncherPresenterTest >> testSummaryShowsTheSavedTimeBeforeTheFolder [

	| root folderApp folderLauncher text |
	root := FileSystem memory root.
	(root / 'Comix') ensureCreateDirectory.
	(CBXMLExporter on: library) writeTo: root / 'Comix' / 'BD.1.xml'.
	folderApp := CBTestComixApplication onFolder: root / 'Comix'.
	folderLauncher := CBLauncherPresenter newApplication: folderApp.
	text := folderLauncher summaryText.
	self assert: (text includesSubstring: (CBLauncherPresenter savedTimeText: folderApp lastSavedTime)).
	self assert: (text endsWith: (root / 'Comix') fullName).
	self assert: (text indexOfSubCollection: 'saved') < (text indexOfSubCollection: (root / 'Comix') fullName)
]

{ #category : 'tests' }
CBLauncherPresenterTest >> testSummaryWithoutFolder [

	self assert: launcher summaryText equals: '5 albums, 2 series — library not saved'
]
