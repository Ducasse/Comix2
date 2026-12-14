"
I am the tool to clean up and unify the authors of the library: a table of the authors (last name, first name, number of albums), filtered while typing, with the albums of the selected authors.

""Suspected duplicates only"" shows the groups of authors that are probably the same person (`CBLibrary>>suspectedDuplicateAuthors`). Rename gives the names of the fields to the selected authors: with one author it fixes a typo in all its albums, with several it merges them into one. ""Remove unused"" forgets the authors of no album.

## Examples

```
CBAuthorsPresenter exampleSuspectedDuplicates
```

## Design Rationale

- Rename and merge are one action: giving an author the name of another one merges them (`CBLibrary>>renameAuthor:lastName:firstName:`). Selecting the duplicates and typing the right names is all it takes.
- Every change goes through my application (`CBComixApplication>>renameAuthors:lastName:firstName:`, `removeUnusedAuthors`), which asks for confirmation, saves the library and refreshes the windows.
- The album counts are computed once per refresh (`CBLibrary>>authorAlbumCounts`), not per row.

## Usage

`CBComixApplication>>openAuthors` and `openAuthorsOn:` (the Authors entry of the Comix world menu) open me as a window. `CBAlbumEditorPresenter>>fixAuthor` (its Fix… button) opens me as a modal dialog on the selected author, since the editor itself is usually modal. I subscribe to `CBLibraryChanged` and unsubscribe when I am closed.
"
Class {
	#name : 'CBAuthorsPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'filterField',
		'duplicatesCheckBox',
		'table',
		'lastNameField',
		'firstNameField',
		'renameButton',
		'removeUnusedButton',
		'albumList',
		'albumCounts'
	],
	#category : 'CBComix-UI-Presenters',
	#package : 'CBComix-UI',
	#tag : 'Presenters'
}

{ #category : 'examples' }
CBAuthorsPresenter class >> exampleSuspectedDuplicates [
	"Open the authors tool showing only the suspected duplicates"

	<example>
	| tool |
	tool := self instanceWithTypos.
	tool duplicatesCheckBox state: true.
	^ tool open
]

{ #category : 'instances' }
CBAuthorsPresenter class >> instanceWithTypos [
	"The authors tool on the sample library with two misspelled authors: 'Gosciny, René' and 'Uderzo, Albert' beside 'Uderzo'"

	<sampleInstance>
	| app album |
	app := CBComixApplication instanceSample.
	album := app library owned detect: [ :each | each number = 4 ] ifNone: [ ^ self newApplication: app ].
	album authors: {
			(app library authorNamed: 'Gosciny, René').
			(app library authorNamed: 'Uderzo, Albert') }.
	^ self newApplication: app
]

{ #category : 'accessing' }
CBAuthorsPresenter >> albumCountOf: anAuthor [

	^ albumCounts at: anAuthor ifAbsent: [ 0 ]
]

{ #category : 'updating' }
CBAuthorsPresenter >> authorsToShow [
	"Answer the authors matching the filter, sorted by name; only the suspected duplicates, group by group, when asked"

	| query candidates |
	query := CBLibrary searchNormalize: filterField text asString.
	candidates := duplicatesCheckBox state
		              ifTrue: [ self library suspectedDuplicateAuthors flatCollect: [ :each | each ] ]
		              ifFalse: [ self library allAuthors asArray sorted: [ :each | CBLibrary searchNormalize: each name ] ascending ].
	^ (candidates select: [ :each | (CBLibrary searchNormalize: each name) includesSubstring: query ]) asArray
]

{ #category : 'initialization' }
CBAuthorsPresenter >> connectPresenters [

	filterField whenTextChangedDo: [ self refreshAuthors ].
	duplicatesCheckBox whenChangedDo: [ self refreshAuthors ].
	table whenSelectionChangedDo: [ self showSelection ].
	renameButton action: [ self renameSelectedAuthors ].
	removeUnusedButton action: [ self removeUnusedAuthors ].
	self application whenLibraryChangedDo: [ self refresh ] for: self
]

{ #category : 'layout' }
CBAuthorsPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 4;
				   add: filterField;
				   add: duplicatesCheckBox expand: false;
				   add: removeUnusedButton expand: false;
				   yourself)
		  expand: false;
		  add: (SpPanedLayout newLeftToRight
				   positionOfSlider: 55 percent;
				   add: table;
				   add: (SpBoxLayout newTopToBottom
						    spacing: 4;
						    add: lastNameField expand: false;
						    add: firstNameField expand: false;
						    add: renameButton expand: false;
						    add: 'Albums of the selected authors' expand: false;
						    add: albumList;
						    yourself);
				   yourself);
		  yourself
]

{ #category : 'accessing' }
CBAuthorsPresenter >> displayedAlbums [

	^ albumList items
]

{ #category : 'accessing' }
CBAuthorsPresenter >> displayedAuthors [

	^ table items
]

{ #category : 'accessing' }
CBAuthorsPresenter >> duplicatesCheckBox [

	^ duplicatesCheckBox
]

{ #category : 'accessing' }
CBAuthorsPresenter >> filterField [

	^ filterField
]

{ #category : 'accessing' }
CBAuthorsPresenter >> firstNameField [

	^ firstNameField
]

{ #category : 'initialization' }
CBAuthorsPresenter >> initializeDialogWindow: aDialogWindowPresenter [

	aDialogWindowPresenter
		title: 'Comix — Authors';
		initialExtent: 850 @ 550;
		addDefaultButton: 'Close' do: [ :dialog | dialog close ];
		whenClosedDo: [ self application unsubscribe: self ]
]

{ #category : 'initialization' }
CBAuthorsPresenter >> initializePresenters [

	albumCounts := IdentityDictionary new.
	filterField := self newTextInput
		               placeholder: 'Filter authors…';
		               yourself.
	duplicatesCheckBox := self newCheckBox
		                      label: 'Suspected duplicates only';
		                      help: 'Show only the authors whose names are probably the same person';
		                      yourself.
	self initializeTable.
	lastNameField := self newTextInput
		                 placeholder: 'Last name';
		                 yourself.
	firstNameField := self newTextInput
		                  placeholder: 'First name';
		                  yourself.
	renameButton := self newButton
		                label: 'Rename';
		                help: 'Give the selected authors these names: several authors are merged into one';
		                yourself.
	removeUnusedButton := self newButton
		                      label: 'Remove unused';
		                      help: 'Forget the authors of no album';
		                      yourself.
	albumList := self newList
		             display: [ :album | album displayString ];
		             yourself.
	self refresh
]

{ #category : 'initialization' }
CBAuthorsPresenter >> initializeTable [

	table := self newTable.
	table
		beMultipleSelection;
		addColumn: (SpStringTableColumn title: 'Last name' evaluated: [ :author | author lastName ]);
		addColumn: (SpStringTableColumn title: 'First name' evaluated: [ :author | author firstName ]);
		addColumn: ((SpStringTableColumn title: 'Albums' evaluated: [ :author | (self albumCountOf: author) printString ])
				 width: 60;
				 yourself)
]

{ #category : 'initialization' }
CBAuthorsPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Comix — Authors';
		initialExtent: 850 @ 550;
		whenClosedDo: [ self application unsubscribe: self ]
]

{ #category : 'accessing' }
CBAuthorsPresenter >> lastNameField [

	^ lastNameField
]

{ #category : 'accessing' }
CBAuthorsPresenter >> library [

	^ self application library
]

{ #category : 'updating' }
CBAuthorsPresenter >> refresh [

	albumCounts := self library authorAlbumCounts.
	self refreshAuthors
]

{ #category : 'updating' }
CBAuthorsPresenter >> refreshAuthors [
	"Refilter the authors, keeping the selected ones that are still listed"

	| selected listed |
	selected := table selectedItems.
	listed := self authorsToShow.
	table items: listed.
	table selectItems: (selected select: [ :each | listed includes: each ]).
	self showSelection
]

{ #category : 'actions' }
CBAuthorsPresenter >> removeUnusedAuthors [

	self application removeUnusedAuthors
]

{ #category : 'actions' }
CBAuthorsPresenter >> renameSelectedAuthors [
	"Give the selected authors the names of the fields, through the application, and select the remaining author"

	(self application
		 renameAuthors: table selectedItems
		 lastName: lastNameField text asString
		 firstName: firstNameField text asString) ifNotNil: [ :author | self selectAuthor: author ]
]

{ #category : 'accessing' }
CBAuthorsPresenter >> selectAuthor: anAuthor [

	(table items includes: anAuthor) ifFalse: [
			filterField text: ''.
			duplicatesCheckBox state: false ].
	table selectItems: { anAuthor }.
	self showSelection
]

{ #category : 'updating' }
CBAuthorsPresenter >> showSelection [
	"Show the names of the first selected author and the albums of all the selected ones"

	| selected |
	selected := table selectedItems.
	selected
		ifEmpty: [
				lastNameField text: ''.
				firstNameField text: ''.
				albumList items: #(  ) ]
		ifNotEmpty: [
				lastNameField text: selected first lastName.
				firstNameField text: selected first firstName.
				albumList items:
					(CBLookupPresenter sortedBySeriesAndNumber:
						 (selected flatCollect: [ :each | self library albumsOfAuthor: each ]) asIdentitySet) ]
]

{ #category : 'accessing' }
CBAuthorsPresenter >> table [

	^ table
]
