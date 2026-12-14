"
I am the ""Do I have it?"" window: a search field over a sortable table of all owned albums.

Responsibility:
- filter the owned albums while typing (words, case and accent insensitive, debounced),
- show Series | No. | Title | Authors | Year | Original, sorted by series then number,
- show the count of matching albums over the total,
- open the editor (double click, menu), the series window, remove an album, create a new one.

Collaborators:
- CBComixApplication (my application) performs every action and tells me to refresh,
- CBLibrary, CBAlbum.

Public API and Key Messages:
	(CBLookupPresenter newApplication: app) open.
	aLookup searchFor: 'asterix goscinny'.
	aLookup refresh.

Internal Representation:
	searchField: <SpTextInputFieldPresenter>
	table: <SpTablePresenter> of CBAlbum
	countLabel: <SpLabelPresenter> 'n / total albums'
	newButton, refreshButton: <SpButtonPresenter>
	searchGeneration: <Integer> incremented at each keystroke, used to debounce the search
"
Class {
	#name : 'CBLookupPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'searchField',
		'table',
		'countLabel',
		'newButton',
		'refreshButton',
		'searchGeneration'
	],
	#category : 'CBComix-UI-Presenters',
	#package : 'CBComix-UI',
	#tag : 'Presenters'
}

{ #category : 'printing' }
CBLookupPresenter class >> authorsText: anAlbum [

	^ ', ' join: (anAlbum authors collect: [ :each | each name ])
]

{ #category : 'printing' }
CBLookupPresenter class >> numberText: anInteger [
	"0 means unknown and is shown empty."

	^ anInteger > 0
		  ifTrue: [ anInteger printString ]
		  ifFalse: [ '' ]
]

{ #category : 'sorting' }
CBLookupPresenter class >> sortedBySeriesAndNumber: albums [
	"Normalize each series name once, not at each comparison: this matters with thousands of albums."

	| keyed |
	keyed := albums asArray collect: [ :each | (CBLibrary searchNormalize: each series name) -> each ].
	keyed sort: [ :a :b |
			a key = b key
				ifTrue: [ a value number <= b value number ]
				ifFalse: [ a key < b key ] ].
	^ keyed collect: [ :each | each value ]
]

{ #category : 'initialization' }
CBLookupPresenter >> albumActions [

	^ SpActionGroup new
		  addActionWith: [ :action |
				  action
					  name: 'Edit';
					  action: [ self editSelectedAlbum ] ];
		  addActionWith: [ :action |
				  action
					  name: 'Open series';
					  action: [ self openSeriesOfSelectedAlbum ] ];
		  addActionWith: [ :action |
				  action
					  name: 'Remove';
					  action: [ self removeSelectedAlbum ] ];
		  yourself
]

{ #category : 'initialization' }
CBLookupPresenter >> connectPresenters [

	searchField whenTextChangedDo: [ self scheduleSearch ].
	table whenActivatedDo: [ :selection | self editSelectedAlbum ].
	newButton action: [ self application openNewAlbumEditor ].
	refreshButton action: [ self refresh ].
	self application whenLibraryChangedDo: [ self refresh ] for: self
]

{ #category : 'accessing' }
CBLookupPresenter >> countText [

	^ countLabel label
]

{ #category : 'layout' }
CBLookupPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 4;
				   add: searchField;
				   add: newButton expand: false;
				   add: refreshButton expand: false;
				   yourself)
		  expand: false;
		  add: table;
		  add: countLabel expand: false;
		  yourself
]

{ #category : 'accessing' }
CBLookupPresenter >> displayedAlbums [

	^ table items
]

{ #category : 'actions' }
CBLookupPresenter >> editSelectedAlbum [

	table selectedItems do: [ :each | self application openEditorOn: each ]
]

{ #category : 'initialization' }
CBLookupPresenter >> initializePresenters [

	searchGeneration := 0.
	searchField := self newTextInput
		               placeholder: 'Search title, series, author…';
		               yourself.
	table := self newTable.
	table
		addColumn: ((SpStringTableColumn title: 'Series' evaluated: [ :album | album series name ])
				 sortFunction: [ :album | CBLibrary searchNormalize: album series name ] ascending;
				 yourself);
		addColumn: ((SpStringTableColumn title: 'No.' evaluated: [ :album | self class numberText: album number ])
				 width: 50;
				 sortFunction: #number ascending;
				 yourself);
		addColumn: ((SpStringTableColumn title: 'Title' evaluated: [ :album | album title ])
				 sortFunction: [ :album | CBLibrary searchNormalize: album title ] ascending;
				 yourself);
		addColumn: ((SpStringTableColumn title: 'Authors' evaluated: [ :album | self class authorsText: album ])
				 sortFunction: [ :album | CBLibrary searchNormalize: (self class authorsText: album) ] ascending;
				 yourself);
		addColumn: ((SpStringTableColumn title: 'Year' evaluated: [ :album | self class numberText: album year ])
				 width: 60;
				 sortFunction: #year ascending;
				 yourself);
		addColumn: ((SpStringTableColumn title: 'Original' evaluated: [ :album |
						  album isOriginal
							  ifTrue: [ '✓' ]
							  ifFalse: [ '' ] ])
				 width: 70;
				 sortFunction: #isOriginal ascending;
				 yourself).
	table actions: self albumActions.
	countLabel := self newLabel.
	newButton := self newButton
		             label: 'New album';
		             yourself.
	refreshButton := self newButton
		                 label: 'Refresh';
		                 yourself.
	self refresh
]

{ #category : 'initialization' }
CBLookupPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Comix — Lookup';
		initialExtent: 900 @ 600;
		whenClosedDo: [ self application unsubscribe: self ]
]

{ #category : 'actions' }
CBLookupPresenter >> openSeriesOfSelectedAlbum [

	table selectedItems do: [ :each | self application openSeriesOn: each series ]
]

{ #category : 'updating' }
CBLookupPresenter >> refresh [

	| all matching |
	all := self application library owned albums.
	matching := all select: [ :each | each matchesQuery: searchField text asString ].
	table items: (self class sortedBySeriesAndNumber: matching).
	countLabel label: matching size printString , ' / ' , all size printString , ' albums'
]

{ #category : 'actions' }
CBLookupPresenter >> removeSelectedAlbum [

	table selectedItems do: [ :each | self application removeAlbum: each ]
]

{ #category : 'searching' }
CBLookupPresenter >> scheduleSearch [
	"Refresh only when no key was typed during the last 200 ms."

	| generation |
	searchGeneration := searchGeneration + 1.
	generation := searchGeneration.
	[
		(Delay forMilliseconds: 200) wait.
		generation = searchGeneration ifTrue: [ self application defer: [ self refresh ] ] ] fork
]

{ #category : 'searching' }
CBLookupPresenter >> searchFor: aString [
	"Search immediately, without waiting for the debounce."

	searchField text: aString.
	self refresh
]

{ #category : 'accessing' }
CBLookupPresenter >> selectAlbum: anAlbum [

	table selectItem: anAlbum
]
