"
I am the series window, used to check the gaps of a series: a filterable list of the series and, for the selected series, its owned albums with the missing numbers.

The album list (`CBSeriesLine`) shows the owned albums by number, greyed lines for the missing ranges in between, then the unnumbered albums under a heading. A summary line lists the missing numbers. Double clicking an album opens the editor in a dialog. Ticking The ""New album in this series"" item of the menus of the series and of the albums adds a new album to the selected series at once, numbered after its last album and sharing the authors, publisher and original state of the selected album (or of the last album); the list shows it and the editor opens on it, for its title. The ""Clone album"" menu item of an album adds a copy of it at once (another edition for example) and edits the copy; ""Remove album"" removes it after confirmation. The ""Remove series"" menu item of a series removes it with all its albums, after confirmation. ""Complete series"" marks the selected series as finished (no album is missing after the last one) and saves the library. ""Edit beside"" shows a `CBAlbumEditorPresenter` beside the albums, filled with the selected album, with a Save button.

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
		'saveButton',
		'completeCheckBox'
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

{ #category : 'menus' }
CBSeriesPresenter >> albumMenu [
	"Answer the menu of the album list: a new album of the series, like the clicked album (like the last album on a missing number line); a clone of the clicked album, and its removal"

	| menu |
	menu := self newMenu.
	menu addGroup: [ :group |
			seriesTable selectedItem ifNotNil: [
					group addItem: [ :item |
							item
								name: 'New album in this series';
								action: [ self newAlbumInSelectedSeries ] ] ].
			self hasSelectedAlbum ifTrue: [
					group addItem: [ :item |
							item
								name: 'Clone album';
								help: 'A new album with the same values, for example another edition';
								action: [ self cloneSelectedAlbum ] ].
					group addItem: [ :item |
							item
								name: 'Remove album';
								help: 'Remove this album from the library, after confirmation';
								action: [ self removeSelectedAlbum ] ] ] ].
	^ menu
]

{ #category : 'actions' }
CBSeriesPresenter >> cloneSelectedAlbum [
	"Add a copy of the selected album and edit it; a missing number line has none"

	albumList selectedItem ifNil: [ ^ self ].
	albumList selectedItem withAlbumDo: [ :album | self editAddedAlbum: (self application cloneAlbum: album) ]
]

{ #category : 'accessing' }
CBSeriesPresenter >> completeCheckBox [

	^ completeCheckBox
]

{ #category : 'initialization' }
CBSeriesPresenter >> connectPresenters [

	seriesFilter whenTextChangedDo: [ self refreshSeries ].
	seriesTable whenSelectionChangedDo: [
			self refreshAlbums.
			self selectFirstAlbum ].
	completeCheckBox whenChangedDo: [ :state | self markSelectedSeriesComplete: state ].
	albumList whenSelectionChangedDo: [ self editSelectedLine ].
	albumList whenActivatedDo: [ :selection | self openEditorsOn: selection selectedItems ].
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

{ #category : 'actions' }
CBSeriesPresenter >> editAddedAlbum: anAlbum [
	"Select anAlbum, just added and listed by the refresh, and show it in the editor.
	The editor is filled before being shown: setting a completion field just added to an open window fails in Morphic"

	self selectSeries: anAlbum series.
	self selectAlbum: anAlbum.
	editor edit: anAlbum.
	self showEditor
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

{ #category : 'testing' }
CBSeriesPresenter >> hasSelectedAlbum [

	^ albumList selectedItem isNotNil and: [ albumList selectedItem isPlaceholder not ]
]

{ #category : 'initialization' }
CBSeriesPresenter >> initializeAlbumList [

	albumList := self newList.
	albumList
		display: [ :line | line label ];
		displayColor: [ :line |
				line isPlaceholder
					ifTrue: [ Color gray ]
					ifFalse: [ self theme textColor ] ];
		contextMenu: [ self albumMenu ]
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
	completeCheckBox := self newCheckBox
		                    label: 'Complete series';
		                    help: 'The series is finished: no album is missing after the last one';
		                    disable;
		                    yourself.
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
				 yourself);
		contextMenu: [ self seriesMenu ]
]

{ #category : 'initialization' }
CBSeriesPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Comix — Series';
		initialExtent: 1150 @ 650;
		whenClosedDo: [
				self application unsubscribe: self.
				self application unsubscribe: editor ]
]

{ #category : 'testing' }
CBSeriesPresenter >> isShowingEditor [

	^ editorCheckBox state
]

{ #category : 'private' }
CBSeriesPresenter >> lastAlbumOfSelectedSeries [

	^ seriesTable selectedItem sortedAlbums ifEmpty: [ nil ] ifNotEmpty: [ :albums | albums last ]
]

{ #category : 'layout' }
CBSeriesPresenter >> layoutShowingEditor: aBoolean [
	"Answer my layout: the series, then the albums, with the editor and its Save button beside them when aBoolean is true"

	| albums |
	albums := SpBoxLayout newTopToBottom
		          spacing: 4;
		          add: summaryLabel expand: false;
		          add: (SpBoxLayout newLeftToRight
				           spacing: 8;
				           add: editorCheckBox expand: false;
				           add: completeCheckBox expand: false;
				           yourself)
		          expand: false;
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

{ #category : 'actions' }
CBSeriesPresenter >> markSelectedSeriesComplete: aBoolean [

	seriesTable selectedItem ifNotNil: [ :series | self application series: series complete: aBoolean ]
]

{ #category : 'private' }
CBSeriesPresenter >> modelAlbum [
	"Answer the album a new album copies: the selected one, or the last album of the selected series"

	albumList selectedItem ifNotNil: [ :line | line withAlbumDo: [ :album | ^ album ] ].
	^ self lastAlbumOfSelectedSeries
]

{ #category : 'actions' }
CBSeriesPresenter >> newAlbumInSelectedSeries [
	"Show the editor on a new album of the selected series, like the selected album, or like the last album of the series when no album is selected"

	self newAlbumLike: self modelAlbum
]

{ #category : 'actions' }
CBSeriesPresenter >> newAlbumLike: anAlbum [
	"Add a new album to the selected series, sharing the authors of anAlbum (nil for none), and edit it"

	seriesTable selectedItem ifNil: [ ^ self ].
	self editAddedAlbum: (self application addAlbumIn: seriesTable selectedItem like: anAlbum)
]

{ #category : 'actions' }
CBSeriesPresenter >> openEditorsOn: someLines [
	"Open an album editor on each album of someLines; placeholder lines have none"

	someLines do: [ :line | line withAlbumDo: [ :album | self application openEditorOn: album ] ]
]

{ #category : 'updating' }
CBSeriesPresenter >> refresh [

	self refreshSeries.
	self refreshAlbums
]

{ #category : 'updating' }
CBSeriesPresenter >> refreshAlbums [
	"Show the albums of the selected series and whether it is complete. Showing it changes nothing: the application ignores a complete state equal to the current one"

	seriesTable selectedItems
		ifEmpty: [
				albumList items: #(  ).
				summaryLabel label: ''.
				completeCheckBox
					state: false;
					disable ]
		ifNotEmpty: [ :selection |
				albumList items: (self class linesFor: selection first).
				summaryLabel label: (self class summaryFor: selection first).
				completeCheckBox
					state: selection first isComplete;
					enable ]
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

{ #category : 'actions' }
CBSeriesPresenter >> removeSelectedAlbum [
	"Remove the selected album after confirmation; a missing number line has none"

	albumList selectedItem ifNil: [ ^ self ].
	albumList selectedItem withAlbumDo: [ :album | self application removeAlbum: album ]
]

{ #category : 'actions' }
CBSeriesPresenter >> removeSelectedSeries [
	"Remove the selected series and its albums, after confirmation"

	seriesTable selectedItem ifNotNil: [ :series | self application removeSeries: series ]
]

{ #category : 'accessing' }
CBSeriesPresenter >> saveButton [

	^ saveButton
]

{ #category : 'actions' }
CBSeriesPresenter >> saveEditedAlbum [
	"Save the album shown in the editor, new or not, then select it again. Answer whether it was saved.
	Saving refreshes me, which selects the first album of the series and edits it: the edited album is noted before"

	| wasNew edited |
	wasNew := editor isNew.
	edited := editor album.
	editor save ifFalse: [ ^ false ].
	wasNew ifTrue: [ edited := editor album ].
	self selectSeries: edited series.
	self selectAlbum: edited.
	editor edit: edited.
	^ true
]

{ #category : 'accessing' }
CBSeriesPresenter >> selectAlbum: anAlbum [

	albumList items detect: [ :each | each hasAlbum: anAlbum ] ifFound: [ :line | albumList selectItem: line ]
]

{ #category : 'selecting' }
CBSeriesPresenter >> selectFirstAlbum [
	"Select the first owned album of the selected series, so that the editor shows an album of that series"

	albumList items detect: [ :line | line isPlaceholder not ] ifFound: [ :line | albumList selectItem: line ]
]

{ #category : 'selecting' }
CBSeriesPresenter >> selectSeries: aSeries [
	"Select aSeries; the selection change shows its albums and selects the first one"

	seriesFilter text: ''.
	self refreshSeries.
	seriesTable selectItem: aSeries
]

{ #category : 'accessing' }
CBSeriesPresenter >> selectedSeries [

	^ seriesTable selectedItem
]

{ #category : 'menus' }
CBSeriesPresenter >> seriesMenu [
	"Answer the menu of the series table: a new album of the clicked series, like its last album, and the removal of the series"

	| menu |
	menu := self newMenu.
	menu addGroup: [ :group |
			seriesTable selectedItem ifNotNil: [
					group addItem: [ :item |
							item
								name: 'New album in this series';
								action: [ self newAlbumLike: self lastAlbumOfSelectedSeries ] ].
					group addItem: [ :item |
							item
								name: 'Remove series';
								help: 'Remove this series and all its albums, after confirmation';
								action: [ self removeSelectedSeries ] ] ] ].
	^ menu
]

{ #category : 'actions' }
CBSeriesPresenter >> showEditor [

	editorCheckBox state: true.
	saveButton enable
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
