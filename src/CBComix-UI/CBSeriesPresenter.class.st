"
I am the series window used to check gaps: a searchable list of series and, for the selected series, its owned albums with the missing numbers.

Responsibility:
- list the series (name, owned count, complete check) filtered while typing,
- list the albums of the selected series by number, with greyed lines for missing ranges and the unnumbered albums at the end,
- summarize the missing numbers (e.g. 'Missing: 3, 7, 9–11'),
- open the editor on an album.

Collaborators:
- CBComixApplication, CBLibrary, CBSeries, CBSeriesLine.

Public API and Key Messages:
	(CBSeriesPresenter newApplication: app) open.
	aSeriesPresenter selectSeries: aSeries.
	aSeriesPresenter refresh.

Internal Representation:
	seriesFilter: <SpTextInputFieldPresenter>
	seriesTable: <SpTablePresenter> of CBSeries
	albumList: <SpListPresenter> of CBSeriesLine
	summaryLabel: <SpLabelPresenter>
"
Class {
	#name : 'CBSeriesPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'seriesFilter',
		'seriesTable',
		'albumList',
		'summaryLabel'
	],
	#category : 'CBComix-UI-Presenters',
	#package : 'CBComix-UI',
	#tag : 'Presenters'
}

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

{ #category : 'initialization' }
CBSeriesPresenter >> connectPresenters [

	seriesFilter whenTextChangedDo: [ self refreshSeries ].
	seriesTable whenSelectionChangedDo: [ self refreshAlbums ].
	albumList whenActivatedDo: [ :selection |
		selection selectedItems do: [ :line | line withAlbumDo: [ :album | self application openEditorOn: album ] ] ].
	self application whenLibraryChangedDo: [ self refresh ] for: self
]

{ #category : 'layout' }
CBSeriesPresenter >> defaultLayout [

	^ SpPanedLayout newLeftToRight
		  positionOfSlider: 40 percent;
		  add: (SpBoxLayout newTopToBottom
				   spacing: 4;
				   add: seriesFilter expand: false;
				   add: seriesTable;
				   yourself);
		  add: (SpBoxLayout newTopToBottom
				   spacing: 4;
				   add: summaryLabel expand: false;
				   add: albumList;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
CBSeriesPresenter >> displayedLines [

	^ albumList items
]

{ #category : 'accessing' }
CBSeriesPresenter >> displayedSeries [

	^ seriesTable items
]

{ #category : 'accessing' }
CBSeriesPresenter >> filterSeries: aString [

	seriesFilter text: aString.
	self refreshSeries
]

{ #category : 'initialization' }
CBSeriesPresenter >> initializePresenters [

	seriesFilter := self newTextInput
		                placeholder: 'Filter series…';
		                yourself.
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
				 yourself).
	albumList := self newList.
	albumList
		display: [ :line | line label ];
		displayColor: [ :line |
				line isPlaceholder
					ifTrue: [ Color gray ]
					ifFalse: [ self theme textColor ] ].
	summaryLabel := self newLabel.
	self refresh
]

{ #category : 'initialization' }
CBSeriesPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Comix — Series';
		initialExtent: 900 @ 600;
		whenClosedDo: [ self application unsubscribe: self ]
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
