"
I am the Spec application of a comic library. I open its windows and perform every change made through the UI, so that the windows stay in sync.

My windows are the launcher (`CBLauncherPresenter`, opened by `start`), the lookup window (`CBLookupPresenter`), the series window (`CBSeriesPresenter`), the modal album editor (`CBAlbumEditorPresenter`) and the preferences dialog (`CBPreferencesPresenter`). After each change of my library I save it in my library folder, then announce `CBLibraryChanged` and the open windows refresh.

## Examples

```
CBComixApplication exampleLookupAndSeries
```

## Design Rationale

- Presenters never change the library themselves: they call `createAlbumFrom:`, `saveAlbum:from:` or `removeAlbum:`. Saving and the change announcement happen in one place, `announceChange`.
- My library is kept in a folder of versions (`CBLibraryArchive`): one BD.<number>.xml file per session and day. Opening a folder loads its latest version without writing; the first change writes a new version. When the folder holds no version, I keep my library and save it as the first version, so that the library of the image is not lost.
- The folder is a preference of the shared application only: `CBComixApplication class>>default` reads it from, and `libraryFolder:` writes it to, the preferences file (`<preferences>/Comix/preferences.ston`). Applications created with `on:` keep no folder and save nothing.
- Confirmations go through `confirm:` and `inform:` of the application, so that a subclass can answer them without opening a dialog (`CBTestComixApplication`).

## Usage

1. `CBComixApplication class>>default` is the application of the Comix world menu entries (`menuCommandOn:`): it works on the remembered folder (by default `~/Documents/Comix`), so its windows refresh each other. `CBComixApplication default run` opens its launcher. Closing the editor of new albums (`openNewAlbumEditor`) opens the series window on the last album created. `CBComixApplication class>>reset` forgets it, so that the next one reads the preferences again.
2. `CBComixApplication onFolder: aFolder` works on the library of a folder; `CBComixApplication on: aLibrary` works on a library without saving it. Opening a folder makes its library `CBLibrary current`.
3. Presenters reach me as their application and subscribe with `whenLibraryChangedDo:for:`; they unsubscribe (`unsubscribe:`) when their window closes.
4. `libraryFolder:` (the Preferences… menu entry) switches to another folder. `importXMLFile:` (the Import XML button and menu entry, through `chooseXMLFileToImport`, on a file chosen from my library folder, or from the image directory when I have none) replaces my library after confirmation and saves it as a new version.

Changes made to the library from a script are neither saved nor announced: send `announceChange` to save them and refresh the windows.
"
Class {
	#name : 'CBComixApplication',
	#superclass : 'SpApplication',
	#instVars : [
		'library',
		'announcer',
		'archive',
		'preferencesFile'
	],
	#classInstVars : [
		'default'
	],
	#category : 'CBComix-UI-Application',
	#package : 'CBComix-UI',
	#tag : 'Application'
}

{ #category : 'printing' }
CBComixApplication class >> count: anInteger of: aNoun [
	"Answer '1 author' or '3 authors'"

	^ self count: anInteger of: aNoun plural: aNoun , 's'
]

{ #category : 'printing' }
CBComixApplication class >> count: anInteger of: aNoun plural: aPluralNoun [
	"Answer '1 series' or '3 series'"

	^ '{1} {2}' format: {
			  anInteger.
			  (anInteger = 1
				   ifTrue: [ aNoun ]
				   ifFalse: [ aPluralNoun ]) }
]

{ #category : 'accessing' }
CBComixApplication class >> default [
	"The application shared by the world menu entries, so that its windows refresh each other.
	It works on the library folder remembered in the preferences file."

	^ default ifNil: [
			  default := (self onFolder: (self libraryFolderIn: self defaultPreferencesFile))
				             preferencesFile: self defaultPreferencesFile;
				             yourself ]
]

{ #category : 'preferences' }
CBComixApplication class >> defaultLibraryFolder [

	^ (FileLocator documents / 'Comix') asFileReference
]

{ #category : 'preferences' }
CBComixApplication class >> defaultPreferencesFile [
	"Answer the file remembering the library folder, in the Pharo preferences folder"

	^ (FileLocator preferences / 'Comix' / 'preferences.ston') asFileReference
]

{ #category : 'examples' }
CBComixApplication class >> exampleLookupAndSeries [
	"Open the lookup and the series windows of one application: a change made in one refreshes the other."

	<example>
	| app |
	app := self instanceSample.
	app openLookup.
	^ app openSeriesOn: (app library seriesNamed: 'Astérix')
]

{ #category : 'instances' }
CBComixApplication class >> instanceSample [
	"An application on the sample library, so that its windows do not touch CBLibrary current."

	<sampleInstance>
	^ self on: CBLibrary instanceSample
]

{ #category : 'import' }
CBComixApplication class >> latestXMLFileIn: aDirectory [
	"Answer the file BD.<number>.xml of aDirectory with the largest number."

	^ (CBLibraryArchive on: aDirectory) latestFile ifNil: [ self error: 'No BD.<number>.xml file in ' , aDirectory fullName ]
]

{ #category : 'preferences' }
CBComixApplication class >> libraryFolderIn: aPreferencesFile [
	"Answer the library folder written in aPreferencesFile, the default folder when the file is missing, unreadable or holds no folder"

	| map |
	aPreferencesFile exists ifFalse: [ ^ self defaultLibraryFolder ].
	map := [ STON fromString: aPreferencesFile contents ]
		       on: STONReaderError
		       do: [ ^ self defaultLibraryFolder ].
	(map isDictionary and: [ (map at: 'libraryFolder' ifAbsent: [ nil ]) isString ]) ifFalse: [ ^ self defaultLibraryFolder ].
	^ (map at: 'libraryFolder') asFileReference
]

{ #category : 'world menu' }
CBComixApplication class >> menuCommandOn: aBuilder [

	<worldMenu>
	(aBuilder item: #Comix)
		order: 900;
		with: [
				(aBuilder item: #'Comix launcher')
					label: 'Launcher';
					help: 'Open the Comix toolbar: albums, series and tools';
					action: [ self default openLauncher ].
				(aBuilder item: #'Comix lookup')
					label: 'Lookup';
					action: [ self default openLookup ].
				(aBuilder item: #'Comix series')
					label: 'Series';
					action: [ self default openSeries ].
				(aBuilder item: #'Comix authors')
					label: 'Authors';
					help: 'Fix and unify the names of the authors';
					action: [ self default openAuthors ].
				(aBuilder item: #'Comix new album')
					label: 'New album…';
					action: [ self default openNewAlbumEditor ].
				(aBuilder item: #'Comix import XML')
					label: 'Import XML…';
					help: 'Replace the library by the content of an XML file, chosen from the library folder';
					action: [ self default chooseXMLFileToImport ].
				(aBuilder item: #'Comix preferences')
					label: 'Preferences…';
					help: 'Choose the folder keeping the versions of the library';
					action: [ self default openPreferences ] ]
]

{ #category : 'import' }
CBComixApplication class >> numberOfXMLFile: aFileReference [
	"Answer 362 for BD.362.xml, 0 when the name has no number."

	^ CBLibraryArchive numberOfFile: aFileReference
]

{ #category : 'instance creation' }
CBComixApplication class >> on: aLibrary [

	^ self new
		  setLibrary: aLibrary;
		  yourself
]

{ #category : 'instance creation' }
CBComixApplication class >> onFolder: aFolder [
	"Answer an application on the latest version of the library kept in aFolder, saving a version after each change"

	^ self new
		  setFolder: aFolder;
		  yourself
]

{ #category : 'scripts' }
CBComixApplication class >> reset [
	"Forget the shared application, so that the next one reads the preferences again"

	<script>
	default := nil
]

{ #category : 'actions' }
CBComixApplication >> addAlbumIn: aSeries like: anAlbum [
	"Add to my library a new album of aSeries, numbered after its last album, sharing the authors, publisher and original state of anAlbum (nil for none). Its title is left to the user. Answer it"

	| album |
	album := CBAlbum new.
	album
		series: aSeries;
		number: aSeries nextNumber.
	anAlbum ifNotNil: [
			album
				publisher: anAlbum publisher;
				isOriginal: anAlbum isOriginal.
			anAlbum authors do: [ :each | album addAuthor: each ] ].
	^ self addNewAlbum: album
]

{ #category : 'private' }
CBComixApplication >> addNewAlbum: anAlbum [

	anAlbum
		entryNumber: library nextEntryNumber;
		entryDate: Date today.
	library addAlbum: anAlbum.
	self announceChange.
	^ anAlbum
]

{ #category : 'announcements' }
CBComixApplication >> announceChange [
	"Save my library after a change, then refresh my windows"

	self saveLibrary.
	self announceRefresh
]

{ #category : 'announcements' }
CBComixApplication >> announceRefresh [

	announcer announce: CBLibraryChanged new
]

{ #category : 'announcements' }
CBComixApplication >> announcer [

	^ announcer
]

{ #category : 'import' }
CBComixApplication >> chooseXMLFileToImport [
	"Let the user choose an XML file, starting in my library folder, and replace my library by its content"

	| selection |
	selection := StOpenFilePresenter new
		             openFolder: self importFolder;
		             title: 'Import a Comix XML file';
		             extensions: #( 'xml' ) named: 'XML files';
		             openModal.
	(selection isNil or: [ selection isEmpty ]) ifTrue: [ ^ false ].
	^ self importXMLFile: selection first asFileReference
]

{ #category : 'actions' }
CBComixApplication >> cloneAlbum: anAlbum [
	"Add to my library a copy of anAlbum, another edition for example. Answer it"

	| album |
	album := CBAlbum new.
	album
		series: anAlbum series;
		number: anAlbum number;
		title: anAlbum title;
		year: anAlbum year;
		publisher: anAlbum publisher;
		isOriginal: anAlbum isOriginal;
		notes: anAlbum notes.
	anAlbum authors do: [ :each | album addAuthor: each ].
	^ self addNewAlbum: album
]

{ #category : 'actions' }
CBComixApplication >> createAlbumFrom: anEditor [
	"Create a new album with the values of anEditor, add it to my library and answer it."

	| album |
	album := CBAlbum new.
	anEditor applyTo: album.
	album
		entryNumber: library nextEntryNumber;
		entryDate: Date today.
	library addAlbum: album.
	self announceChange.
	^ album
]

{ #category : 'opening' }
CBComixApplication >> editorOn: anAlbum [

	^ (CBAlbumEditorPresenter newApplication: self)
		  edit: anAlbum;
		  yourself
]

{ #category : 'import' }
CBComixApplication >> importFolder [
	"Answer where the import starts looking for XML files: my library folder, or the image directory when I have none"

	^ self libraryFolder ifNil: [ FileLocator imageDirectory asFileReference ]
]

{ #category : 'actions' }
CBComixApplication >> importXMLFile: aFileReference [
	"Replace my library by the one read from aFileReference, after confirmation. It becomes CBLibrary current."

	| imported |
	(self confirm: 'Replace the library by the content of ' , aFileReference basename , '?') ifFalse: [ ^ false ].
	imported := CBLibrary fromXMLFile: aFileReference.
	CBLibrary current: imported.
	library := imported.
	self announceChange.
	^ true
]

{ #category : 'initialization' }
CBComixApplication >> initialize [

	super initialize.
	library := CBLibrary current.
	announcer := Announcer new
]

{ #category : 'accessing' }
CBComixApplication >> lastSavedTime [
	"Answer when the latest version of my library was written, nil when I have no folder or no version yet"

	archive ifNil: [ ^ nil ].
	^ archive latestFile ifNotNil: [ :file | file modificationTime ]
]

{ #category : 'accessing' }
CBComixApplication >> library [

	^ library
]

{ #category : 'library folder' }
CBComixApplication >> libraryFolder [
	"Answer the folder keeping the versions of my library, nil when I keep none"

	^ archive ifNotNil: [ archive folder ]
]

{ #category : 'library folder' }
CBComixApplication >> libraryFolder: aFolder [
	"Work on the library kept in aFolder, remember it in my preferences file and refresh my windows"

	self setFolder: aFolder.
	self savePreferences.
	self announceRefresh
]

{ #category : 'library folder' }
CBComixApplication >> loadLibrary [
	"Load the latest version of my folder; when there is none, keep my library and save it as the first version"

	| loaded |
	loaded := archive loadLatest.
	loaded ifNil: [ ^ self saveLibrary ].
	library := loaded.
	CBLibrary current: loaded
]

{ #category : 'opening' }
CBComixApplication >> newAlbumEditor [

	^ (CBAlbumEditorPresenter newApplication: self)
		  beNewAlbum;
		  yourself
]

{ #category : 'opening' }
CBComixApplication >> openAuthors [

	^ (CBAuthorsPresenter newApplication: self)
		  open;
		  yourself
]

{ #category : 'opening' }
CBComixApplication >> openAuthorsOn: anAuthor [

	^ self openAuthors
		  selectAuthor: anAuthor;
		  yourself
]

{ #category : 'opening' }
CBComixApplication >> openEditorOn: anAlbum [

	^ (self editorOn: anAlbum)
		  openModal;
		  yourself
]

{ #category : 'opening' }
CBComixApplication >> openLauncher [

	^ (CBLauncherPresenter newApplication: self)
		  open;
		  yourself
]

{ #category : 'opening' }
CBComixApplication >> openLookup [

	^ (CBLookupPresenter newApplication: self)
		  open;
		  yourself
]

{ #category : 'opening' }
CBComixApplication >> openNewAlbumEditor [
	"Open the editor of new albums; once closed, show the last album created in its series"

	| editor |
	editor := self newAlbumEditor.
	editor openModal.
	editor lastCreatedAlbum ifNotNil: [ :album | (self seriesPresenterOn: album) open ].
	^ editor
]

{ #category : 'opening' }
CBComixApplication >> openPreferences [

	^ (CBPreferencesPresenter newApplication: self)
		  openModal;
		  yourself
]

{ #category : 'opening' }
CBComixApplication >> openSeries [

	^ (CBSeriesPresenter newApplication: self)
		  open;
		  yourself
]

{ #category : 'opening' }
CBComixApplication >> openSeriesOn: aSeries [

	^ self openSeries
		  selectSeries: aSeries;
		  yourself
]

{ #category : 'preferences' }
CBComixApplication >> preferencesFile: aFile [

	preferencesFile := aFile
]

{ #category : 'actions' }
CBComixApplication >> removeAlbum: anAlbum [
	"Remove anAlbum after confirmation. Answer whether it was removed."

	(self confirm: 'Remove ' , anAlbum displayString , '?') ifFalse: [ ^ false ].
	library removeAlbum: anAlbum.
	self announceChange.
	^ true
]

{ #category : 'actions' }
CBComixApplication >> removeAuthors: someAuthors [
	"Remove someAuthors from all their albums and forget them, after confirmation. Answer whether they were removed"

	| albums |
	someAuthors ifEmpty: [ ^ false ].
	albums := (someAuthors flatCollect: [ :each | library albumsOfAuthor: each ]) asIdentitySet.
	(self confirm: ('Remove {1} ({2})? The albums keep their other authors.' format: {
				  (someAuthors size = 1
					   ifTrue: [ '''{1}''' format: { someAuthors anyOne name } ]
					   ifFalse: [ self class count: someAuthors size of: 'author' ]).
				  (self class count: albums size of: 'album') })) ifFalse: [ ^ false ].
	someAuthors do: [ :each | library removeAuthor: each ].
	self announceChange.
	^ true
]

{ #category : 'actions' }
CBComixApplication >> removeSeries: aSeries [
	"Remove aSeries and all its albums after confirmation. Answer whether it was removed"

	(self confirm: ('Remove the series ''{1}'' and its {2}?' format: {
				  aSeries name.
				  (self class count: aSeries albums size of: 'album') })) ifFalse: [ ^ false ].
	library removeSeries: aSeries.
	self announceChange.
	^ true
]

{ #category : 'actions' }
CBComixApplication >> removeUnusedAuthors [
	"Forget the authors of no album after confirmation. Answer whether some were removed"

	| unused |
	unused := library unusedAuthors.
	unused ifEmpty: [
			self inform: 'No unused author.'.
			^ false ].
	(self confirm: ('Remove {1} of no album?' format: { (self class count: unused size of: 'author') })) ifFalse: [ ^ false ].
	library removeUnusedAuthors.
	self announceChange.
	^ true
]

{ #category : 'actions' }
CBComixApplication >> renameAuthors: someAuthors lastName: aLastName firstName: aFirstName [
	"Give someAuthors these names after confirmation: one author is renamed, several are merged into one. Answer the remaining author, nil when nothing changed"

	| albums name remaining |
	(someAuthors isEmpty or: [ aLastName trimBoth isEmpty ]) ifTrue: [ ^ nil ].
	albums := (someAuthors flatCollect: [ :each | library albumsOfAuthor: each ]) asIdentitySet.
	name := CBAuthor nameOfLastName: aLastName firstName: aFirstName.
	(self confirm: ('Rename {1} ({2}) as ''{3}''?' format: {
				  (self class count: someAuthors size of: 'author').
				  (self class count: albums size of: 'album').
				  name })) ifFalse: [ ^ nil ].
	remaining := someAuthors
		             inject: nil
		             into: [ :result :each | library renameAuthor: each lastName: aLastName firstName: aFirstName ].
	self announceChange.
	^ remaining
]

{ #category : 'actions' }
CBComixApplication >> save [
	"Save the library now in the version of the current session, refresh my windows (the launcher shows when it was saved) and tell the user where"

	| file |
	archive ifNil: [ ^ self inform: 'The library has no folder: choose one in Preferences.' ].
	file := archive save: library on: Date today.
	self announceRefresh.
	self inform: 'Library saved in ' , file basename
]

{ #category : 'actions' }
CBComixApplication >> saveAlbum: anAlbum from: anEditor [

	library update: anAlbum with: [ :each | anEditor applyTo: each ].
	self announceChange.
	^ anAlbum
]

{ #category : 'library folder' }
CBComixApplication >> saveLibrary [
	"Write my library in the version of the current session, when I have a folder"

	archive ifNotNil: [ archive save: library on: Date today ]
]

{ #category : 'preferences' }
CBComixApplication >> savePreferences [
	"Write my library folder in my preferences file, when I have one"

	preferencesFile ifNil: [ ^ self ].
	preferencesFile parent ensureCreateDirectory.
	preferencesFile ensureDelete.
	preferencesFile writeStreamDo: [ :stream |
			STON
				put: (Dictionary new
						 at: 'libraryFolder' put: self libraryFolder fullName;
						 yourself)
				onStreamPretty: stream ]
]

{ #category : 'actions' }
CBComixApplication >> series: aSeries complete: aBoolean [
	"Mark aSeries as complete or not, and save the library"

	aSeries isComplete = aBoolean ifTrue: [ ^ self ].
	aSeries isComplete: aBoolean.
	self announceChange
]

{ #category : 'opening' }
CBComixApplication >> seriesPresenterOn: anAlbum [
	"Answer a series presenter showing the series of anAlbum, with anAlbum selected"

	^ (CBSeriesPresenter newApplication: self)
		  selectSeries: anAlbum series;
		  selectAlbum: anAlbum;
		  yourself
]

{ #category : 'initialization' }
CBComixApplication >> setFolder: aFolder [

	archive := CBLibraryArchive on: aFolder.
	self loadLibrary
]

{ #category : 'initialization' }
CBComixApplication >> setLibrary: aLibrary [

	library := aLibrary
]

{ #category : 'running' }
CBComixApplication >> start [
	"Open the launcher, from which the user reaches the albums, the series and the tools"

	self openLauncher
]

{ #category : 'announcements' }
CBComixApplication >> unsubscribe: aSubscriber [

	announcer unsubscribe: aSubscriber
]

{ #category : 'announcements' }
CBComixApplication >> whenLibraryChangedDo: aBlock for: aSubscriber [

	announcer when: CBLibraryChanged do: [ :announcement | aBlock value ] for: aSubscriber
]
