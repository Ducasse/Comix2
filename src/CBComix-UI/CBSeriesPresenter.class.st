"
I am the series window, used to check the gaps of a series: a filterable list of the series and, for the selected series, its owned albums with the missing numbers.

The album list (`CBSeriesLine`) shows the owned albums by number, greyed lines for the missing ranges in between, then the unnumbered albums under a heading. A summary line lists the missing numbers. Double clicking an album opens the editor in a dialog. Ticking ""Edit beside"" shows a `CBAlbumEditorPresenter` beside the albums, filled with the selected album, with a Save button.

## Examples

```
CBSeriesPresenter exampleAsterixGaps
CBSeriesPresenter exampleEditBeside
```

## Design Rationale

- The lines are computed on the class side (`linesFor:`, `summaryFor:`) from a `CBSeries`, so they can be checked without opening a window.
- Missing ranges are greyed placeholders inside the list rather than a separate list, so that the gaps are seen where they are.
- The editor beside the albums is the same presenter as the editor dialog: saving goes through `CBComixApplication>>saveAlbum:from:`, which saves the library and refreshes the windows. Save stays disabled until an album is selected, so that it never creates an album.
- Showing or hiding the editor replaces my whole layout (`updateEditorVisibility` sends `layout:` with `layoutShowingEditor:`). Replacing only the albums pane with a layout (`SpPanedLayout>>replaceSecond:`) fails in Morphic once the window is open.

## Usage

`CBComixApplication>>openSeries` creates and opens me; `openSeriesOn:` also selects a series (used by the lookup window). I subscribe to `CBLibraryChanged`, keep the selected series on refresh when it is still listed, and unsubscribe when my window closes. Selecting a placeholder line keeps the album shown in the editor.
"
Class {
	#name : 'CBSeriesPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'seriesFilter',
		'seriesTable',
		'albumList',
		'summaryLabel',
		'editorCheckBox',
		'editor',
		'saveButton'
	],
	#category : 'CBComix-UI-Presenters',
	#package : 'CBComix-UI',
	#tag : 'Presenters'
}

{ #category : 'examples' }
CBSeriesPresenter class >> exampleAsterixGaps [
	"Open the series window on Astérix: albums 1, 4 and 9 with the missing ranges 2-3 and 5-8 greyed."

	<example>
	| presenter |
	presenter := self instanceSample.
	presenter selectSeries: (presenter application library seriesNamed: 'Astérix').
	^ presenter open
]

{ #category : 'examples' }
CBSeriesPresenter class >> exampleEditBeside [
	"Open the series window on Astérix 4 with the album editor beside the albums"

	<example>
	| presenter |
	presenter := self instanceSample.
	presenter selectSeries: (presenter application library seriesNamed: 'Astérix').
	presenter open.
	presenter albumList selectIndex: 3.
	presenter editorCheckBox state: true.
	^ presenter
]

{ #category : 'instances' }
CBSeriesPresenter class >> instanceSample [

	<sampleInstance>
	^ self newApplication: CBComixApplication instanceSample
]

{ #category : 'lines' }
CBSeriesPresenter class >> linesFor: aSeries [
	"Answer the owned albums by number interleaved with the missing ranges, then the unnumbered albums under a heading."

	| numbered unnumbered keyed lines |
	numbered := aSeries albums select: [ :each | each hasNumber ].
	unnumbered := aSeries albums reject: [ :each | each hasNumber ].
	keyed := OrderedCollection new.
	numbered do: [ :each | keyed add: each number -> (CBSeriesLine album: each) ].
	aSeries missingRanges do: [ :each | keyed add: each first -> (CBSeriesLine missing: each) ].
	lines := ((keyed asArray sorted: #key ascending) collect: [ :each | each value ]) asOrderedCollection.
	unnumbered ifNotEmpty: [
			lines add: (CBSeriesLine heading: 'unnumbered').
			(unnumbered asArray sorted: [ :each | CBLibrary searchNormalize: each title ] ascending) do: [ :each |
				lines add: (CBSeriesLine album: each) ] ].
	^ lines asArray
]

{ #category : 'lines' }
CBSeriesPresenter class >> summaryFor: aSeries [

	| ranges |
	ranges := aSeries missingRanges.
	ranges ifEmpty: [ ^ 'No missing number' ].
	^ 'Missing: ' , (', ' join: (ranges collect: [ :each | CBSeriesLine rangeText: each ]))
]

{ #category : 'accessing' }
CBSeriesPresenter >> albumList [

	^ albumList
]

{ #category : 'initialization' }
CBSeriesPresenter >> connectPresenters [

	seriesFilter whenTextChangedDo: [ self refreshSeries ].
	seriesTable whenSelectionChangedDo: [ self refreshAlbums ].
	albumList whenSelectionChangedDo: [ self editSelectedLine ].
	albumList whenActivatedDo: [ :selection |
		selection selectedItems do: [ :line | line withAlbumDo: [ :album | self application openEditorOn: album ] ] ].
	editorCheckBox whenChangedDo: [ self updateEditorVisibility ].
	saveButton action: [ self saveEditedAlbum ].
	self application whenLibraryChangedDo: [ self refresh ] for: self
]

{ #category : 'layout' }
CBSeriesPresenter >> defaultLayout [

	^ self layoutShowingEditor: false
]

{ #category : 'accessing' }
CBSeriesPresenter >> displayedLines [

	^ albumList items
]

{ #category : 'accessing' }
CBSeriesPresenter >> displayedSeries [

	^ seriesTable items
]

{ #category : 'editor' }
CBSeriesPresenter >> editSelectedLine [
	"Fill the editor with the album of the selected line; a placeholder line changes nothing"

	albumList selectedItem ifNotNil: [ :line |
			line withAlbumDo: [ :album |
					editor edit: album.
					saveButton enable ] ]
]

{ #category : 'accessing' }
CBSeriesPresenter >> editor [

	^ editor
]

{ #category : 'accessing' }
CBSeriesPresenter >> editorCheckBox [

	^ editorCheckBox
]

{ #category : 'accessing' }
CBSeriesPresenter >> filterSeries: aString [

	seriesFilter text: aString.
	self refreshSeries
]

{ #category : 'initialization' }
CBSeriesPresenter >> initializeAlbumList [

	albumList := self newList.
	albumList
		display: [ :line | line label ];
		displayColor: [ :line |
				line isPlaceholder
					ifTrue: [ Color gray ]
					ifFalse: [ self theme textColor ] ]
]

{ #category : 'initialization' }
CBSeriesPresenter >> initializeEditor [

	editorCheckBox := self newCheckBox
		                  label: 'Edit beside';
		                  help: 'Show the album editor beside the albums, on the selected album';
		                  yourself.
	editor := self instantiate: CBAlbumEditorPresenter.
	saveButton := self newButton
		              label: 'Save';
		              disable;
		              yourself
]

{ #category : 'initialization' }
CBSeriesPresenter >> initializePresenters [

	seriesFilter := self newTextInput
		                placeholder: 'Filter series…';
		                yourself.
	self initializeSeriesTable.
	self initializeAlbumList.
	summaryLabel := self newLabel.
	self initializeEditor.
	self refresh
]

{ #category : 'initialization' }
CBSeriesPresenter >> initializeSeriesTable [

	seriesTable := self newTable.
	seriesTable
		addColumn: (SpStringTableColumn title: 'Series' evaluated: [ :series | series name ]);
		addColumn: ((SpStringTableColumn title: 'Owned' evaluated: [ :series | series albums size printString ])
				 width: 60;
				 yourself);
		addColumn: ((SpStringTableColumn title: 'Complete' evaluated: [ :series |
						  series isComplete
							  ifTrue: [ '✓' ]
							  ifFalse: [ '' ] ])
				 width: 70;
				 yourself)
]

{ #category : 'initialization' }
CBSeriesPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Comix — Series';
		initialExtent: 900 @ 600;
		whenClosedDo: [
				self application unsubscribe: self.
				self application unsubscribe: editor ]
]

{ #category : 'testing' }
CBSeriesPresenter >> isShowingEditor [

	^ editorCheckBox state
]

{ #category : 'layout' }
CBSeriesPresenter >> layoutShowingEditor: aBoolean [
	"Answer my layout: the series, then the albums, with the editor and its Save button beside them when aBoolean is true"

	| albums |
	albums := SpBoxLayout newTopToBottom
		          spacing: 4;
		          add: summaryLabel expand: false;
		          add: editorCheckBox expand: false;
		          add: albumList;
		          yourself.
	^ SpPanedLayout newLeftToRight
		  positionOfSlider: (aBoolean
				   ifTrue: [ 30 percent ]
				   ifFalse: [ 40 percent ]);
		  add: (SpBoxLayout newTopToBottom
				   spacing: 4;
				   add: seriesFilter expand: false;
				   add: seriesTable;
				   yourself);
		  add: (aBoolean
				   ifTrue: [
						   SpPanedLayout newLeftToRight
							   positionOfSlider: 45 percent;
							   add: albums;
							   add: (SpBoxLayout newTopToBottom
									    spacing: 4;
									    add: editor;
									    add: saveButton expand: false;
									    yourself);
							   yourself ]
				   ifFalse: [ albums ]);
		  yourself
]

{ #category : 'updating' }
CBSeriesPresenter >> refresh [

	self refreshSeries.
	self refreshAlbums
]

{ #category : 'updating' }
CBSeriesPresenter >> refreshAlbums [

	seriesTable selectedItems
		ifEmpty: [
				albumList items: #(  ).
				summaryLabel label: '' ]
		ifNotEmpty: [ :selection |
				albumList items: (self class linesFor: selection first).
				summaryLabel label: (self class summaryFor: selection first) ]
]

{ #category : 'updating' }
CBSeriesPresenter >> refreshSeries [
	"Refilter the series, keeping the selected one when it is still listed."

	| selected query |
	selected := seriesTable selectedItems.
	query := CBLibrary searchNormalize: seriesFilter text asString.
	seriesTable items:
		((self application library allSeries select: [ :each | (CBLibrary searchNormalize: each name) includesSubstring: query ])
			 asArray sorted: [ :each | CBLibrary searchNormalize: each name ] ascending).
	selected do: [ :each | (seriesTable items includes: each) ifTrue: [ seriesTable selectItem: each ] ]
]

{ #category : 'accessing' }
CBSeriesPresenter >> saveButton [

	^ saveButton
]

{ #category : 'editor' }
CBSeriesPresenter >> saveEditedAlbum [
	"Save the album shown in the editor, then select it again. Answer whether it was saved"

	editor isNew ifTrue: [ ^ false ].
	editor save ifFalse: [ ^ false ].
	self selectAlbum: editor album.
	^ true
]

{ #category : 'accessing' }
CBSeriesPresenter >> selectAlbum: anAlbum [

	albumList items detect: [ :each | each hasAlbum: anAlbum ] ifFound: [ :line | albumList selectItem: line ]
]

{ #category : 'accessing' }
CBSeriesPresenter >> selectSeries: aSeries [

	seriesFilter text: ''.
	self refreshSeries.
	seriesTable selectItem: aSeries.
	self refreshAlbums
]

{ #category : 'accessing' }
CBSeriesPresenter >> summaryText [

	^ summaryLabel label
]

{ #category : 'editor' }
CBSeriesPresenter >> updateEditorVisibility [
	"Switch my layout, adding or removing the editor beside the albums.
	The whole layout is replaced: adding a layout to a pane of an open window (`SpPanedLayout>>#replaceSecond:`) fails in Morphic"

	self layout: (self layoutShowingEditor: self isShowingEditor)
]
