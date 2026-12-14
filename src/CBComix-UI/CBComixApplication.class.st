"
I am the Spec application managing a comic library. I open the windows of the scenarios and perform every change made through the UI.

Responsibility:
- open the lookup window, the series window and the modal album editor,
- create, save and remove albums in my library,
- announce CBLibraryChanged after each change so that open windows refresh,
- import the BD.<number>.xml file with the largest number of the image directory, replacing CBLibrary current,
- ask the user for confirmations (overridden in tests).

CBComixApplication default is the application shared by the world menu entries, so that their windows refresh each other.

Collaborators:
- CBLibrary (the model), CBLookupPresenter, CBSeriesPresenter, CBAlbumEditorPresenter, CBLibraryChanged.

Public API and Key Messages:
	CBComixApplication new run. ""on CBLibrary current""
	(CBComixApplication on: aLibrary) openSeries.
	app removeAlbum: anAlbum.
	app whenLibraryChangedDo: [ ... ] for: aSubscriber.

Internal Representation:
	library: <CBLibrary> the library I manage
	announcer: <Announcer> announces CBLibraryChanged
	

### How to load a file

To load into the library the UI uses (CBLibrary current):

CBLibrary reset.
(CBXMLImporter on: CBLibrary current) importFile: '/path/to/comix.xml' asFileReference.
CBComixApplication new run.

- CBLibrary reset starts from an empty library. Skip it and the import adds to what's already there, so loading the same file twice duplicates every album.
- If a lookup or series window is already open, click Refresh in it. Changes made from a script don't send the change announcement, as we decided in Q10.

To load the file into a separate library without touching current:

(CBComixApplication on: (CBLibrary fromXMLFile: '/path/to/comix.xml' asFileReference)) run.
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
