"
I am the Spec application of a comic library. I open its windows and perform every change made through the UI, so that the windows stay in sync.

My windows are the lookup window (`CBLookupPresenter`), the series window (`CBSeriesPresenter`) and the modal album editor (`CBAlbumEditorPresenter`). After each change of my library I announce `CBLibraryChanged`, and the open windows refresh.

## Examples

```
CBComixApplication exampleLookupAndSeries
```

## Design Rationale

- Presenters never change the library themselves: they call `createAlbumFrom:`, `saveAlbum:from:` or `removeAlbum:`. This keeps the change announcement in one place.
- Confirmations go through `confirm:` and `inform:` of the application, so that a subclass can answer them without opening a dialog (`CBTestComixApplication`).
- `importXMLFile:` replaces my library and `CBLibrary current` instead of adding to them, because importing twice would duplicate every album.

## Usage

1. `CBComixApplication class>>default` is the application shared by the Comix world menu entries (`menuCommandOn:`), so that windows opened from the menu refresh each other. `CBComixApplication new run` opens the lookup window on `CBLibrary current`; `CBComixApplication on: aLibrary` works on another library.
2. Presenters reach me as their application and subscribe with `whenLibraryChangedDo:for:`; they unsubscribe (`unsubscribe:`) when their window closes.
3. The Import XML menu entry sends `importLatestXMLFile`: it reads the BD.<number>.xml file of the image directory with the largest number.

To load a file into the library used by the UI from a playground:

```
CBLibrary reset.
(CBXMLImporter on: CBLibrary current) importFile: '/path/to/comix.xml' asFileReference.
CBComixApplication new run
```

Without `CBLibrary reset`, the import adds to the current library. Changes made from a script announce nothing: click Refresh in the open windows.
"
Class {
	#name : 'CBComixApplication',
	#superclass : 'SpApplication',
	#instVars : [
		'library',
		'announcer'
	],
	#classInstVars : [
		'default'
	],
	#category : 'CBComix-UI-Application',
	#package : 'CBComix-UI',
	#tag : 'Application'
}

{ #category : 'accessing' }
CBComixApplication class >> default [
	"The application shared by the world menu entries, so that its windows refresh each other."

	^ default ifNil: [ default := self new ]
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

	| candidates |
	candidates := (aDirectory filesMatching: 'BD.*.xml') select: [ :each | (self numberOfXMLFile: each) > 0 ].
	candidates ifEmpty: [ ^ self error: 'No BD.<number>.xml file in ' , aDirectory fullName ].
	^ candidates detectMax: [ :each | self numberOfXMLFile: each ]
]

{ #category : 'world menu' }
CBComixApplication class >> menuCommandOn: aBuilder [

	<worldMenu>
	(aBuilder item: #Comix)
		order: 900;
		with: [
				(aBuilder item: #'Comix lookup')
					label: 'Lookup';
					action: [ self default openLookup ].
				(aBuilder item: #'Comix series')
					label: 'Series';
					action: [ self default openSeries ].
				(aBuilder item: #'Comix new album')
					label: 'New album…';
					action: [ self default openNewAlbumEditor ].
				(aBuilder item: #'Comix import XML')
					label: 'Import XML…';
					help: 'Replace the library by the BD.<number>.xml file of the image directory with the largest number';
					action: [ self default importLatestXMLFile ] ]
]

{ #category : 'import' }
CBComixApplication class >> numberOfXMLFile: aFileReference [
	"Answer 362 for BD.362.xml, 0 when the name has no number."

	^ CBAlbumEditorPresenter integerFrom: (aFileReference basename copyFrom: 4 to: aFileReference basename size - 4)
]

{ #category : 'instance creation' }
CBComixApplication class >> on: aLibrary [

	^ self new
		  setLibrary: aLibrary;
		  yourself
]

{ #category : 'announcements' }
CBComixApplication >> announceChange [

	announcer announce: CBLibraryChanged new
]

{ #category : 'announcements' }
CBComixApplication >> announcer [

	^ announcer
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

{ #category : 'actions' }
CBComixApplication >> importLatestXMLFile [

	^ self importXMLFile: (self class latestXMLFileIn: FileLocator imageDirectory asFileReference)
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
CBComixApplication >> library [

	^ library
]

{ #category : 'opening' }
CBComixApplication >> newAlbumEditor [

	^ (CBAlbumEditorPresenter newApplication: self)
		  beNewAlbum;
		  yourself
]

{ #category : 'opening' }
CBComixApplication >> openEditorOn: anAlbum [

	^ (self editorOn: anAlbum)
		  openModal;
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

	^ self newAlbumEditor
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

{ #category : 'actions' }
CBComixApplication >> removeAlbum: anAlbum [
	"Remove anAlbum after confirmation. Answer whether it was removed."

	(self confirm: 'Remove ' , anAlbum displayString , '?') ifFalse: [ ^ false ].
	library removeAlbum: anAlbum.
	self announceChange.
	^ true
]

{ #category : 'actions' }
CBComixApplication >> saveAlbum: anAlbum from: anEditor [

	library update: anAlbum with: [ :each | anEditor applyTo: each ].
	self announceChange.
	^ anAlbum
]

{ #category : 'initialization' }
CBComixApplication >> setLibrary: aLibrary [

	library := aLibrary
]

{ #category : 'running' }
CBComixApplication >> start [

	self openLookup
]

{ #category : 'announcements' }
CBComixApplication >> unsubscribe: aSubscriber [

	announcer unsubscribe: aSubscriber
]

{ #category : 'announcements' }
CBComixApplication >> whenLibraryChangedDo: aBlock for: aSubscriber [

	announcer when: CBLibraryChanged do: [ :announcement | aBlock value ] for: aSubscriber
]
