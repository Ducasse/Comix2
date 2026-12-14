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
CBLauncherPresenterTest >> testSummaryRefreshesWhenTheLibraryChanges [

	app removeAlbum: gaston1.
	self assert: launcher summaryText equals: '4 albums, 2 series — library not saved'
]

{ #category : 'tests' }
CBLauncherPresenterTest >> testSummaryWithoutFolder [

	self assert: launcher summaryText equals: '5 albums, 2 series — library not saved'
]
