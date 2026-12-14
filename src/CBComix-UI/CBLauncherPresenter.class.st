"
I am the Comix toolbar: a small window with one button per tool of `CBComixApplication` (albums, series, new album, authors, import, preferences), and a summary of the library: how many albums and series, and the folder keeping it.

## Examples

```
CBLauncherPresenter exampleSample
```

## Design Rationale

- My buttons are described by `CBLauncherPresenter class>>commands` (label, message sent to the application, help), so that adding a tool is one line, and the tools are opened by the application like from the world menu.
- I refresh my summary on `CBLibraryChanged`.

## Usage

`CBComixApplication>>start` (so `CBComixApplication default run`) and `CBComixApplication>>openLauncher` (the Launcher entry of the Comix world menu) create and open me. I unsubscribe when my window closes.
"
Class {
	#name : 'CBLauncherPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'buttons',
		'folderLabel'
	],
	#category : 'CBComix-UI-Presenters',
	#package : 'CBComix-UI',
	#tag : 'Presenters'
}

{ #category : 'commands' }
CBLauncherPresenter class >> commands [
	"Answer my buttons: label, message sent to the application, help"

	^ #( #( 'Albums' #openLookup 'Search the owned albums: "Do I have it?"' )
	     #( 'Series' #openSeries 'Check the series and their missing numbers' )
	     #( 'New album' #openNewAlbumEditor 'Enter new albums' ) #( 'Authors' #openAuthors 'Fix and unify the names of the authors' )
	     #( 'Import XML' #importLatestXMLFile 'Replace the library by the BD.<number>.xml file of the image directory with the largest number' )
	     #( 'Save' #save 'Save the library now in the library folder (changes are also saved automatically)' )
	     #( 'Preferences' #openPreferences 'Choose the folder keeping the versions of the library' ) )
]

{ #category : 'examples' }
CBLauncherPresenter class >> exampleSample [
	"Open the launcher on the sample library"

	<example>
	^ self instanceSample open
]

{ #category : 'instances' }
CBLauncherPresenter class >> instanceSample [

	<sampleInstance>
	^ self newApplication: CBComixApplication instanceSample
]

{ #category : 'accessing' }
CBLauncherPresenter >> buttons [

	^ buttons
]

{ #category : 'initialization' }
CBLauncherPresenter >> connectPresenters [

	self application whenLibraryChangedDo: [ self refresh ] for: self
]

{ #category : 'layout' }
CBLauncherPresenter >> defaultLayout [

	| row |
	row := SpBoxLayout newLeftToRight spacing: 4.
	buttons do: [ :each | row add: each ].
	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: row expand: false;
		  add: folderLabel expand: false;
		  yourself
]

{ #category : 'initialization' }
CBLauncherPresenter >> initializePresenters [

	buttons := self class commands collect: [ :each |
			           self newButton
				           label: each first;
				           help: each third;
				           action: [ self application perform: each second ];
				           yourself ].
	folderLabel := self newLabel.
	self refresh
]

{ #category : 'initialization' }
CBLauncherPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Comix';
		initialExtent: 640 @ 90;
		whenClosedDo: [ self application unsubscribe: self ]
]

{ #category : 'updating' }
CBLauncherPresenter >> refresh [

	folderLabel label: self summaryText
]

{ #category : 'accessing' }
CBLauncherPresenter >> summaryText [
	"Answer the size of the library and the folder keeping it"

	| library |
	library := self application library.
	^ '{1}, {2} — {3}' format: {
			  (CBComixApplication count: library owned size of: 'album').
			  (CBComixApplication count: library allSeries size of: 'series' plural: 'series').
			  (self application libraryFolder ifNil: [ 'library not saved' ] ifNotNil: [ :folder | folder fullName ]) }
]
