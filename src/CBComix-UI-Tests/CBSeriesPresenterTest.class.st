"
I test `CBSeriesPresenter` without opening it: filtering the series, the lines with gaps and unnumbered albums, and keeping the selection on refresh.
"
Class {
	#name : 'CBSeriesPresenterTest',
	#superclass : 'CBComixUITestCase',
	#category : 'CBComix-UI-Tests-Tests',
	#package : 'CBComix-UI-Tests',
	#tag : 'Tests'
}

{ #category : 'helpers' }
CBSeriesPresenterTest >> presentersIn: aLayout [
	"Answer the presenters of aLayout and of its sub layouts"

	^ aLayout children flatCollect: [ :each |
			  (each isKindOf: SpPresenter)
				  ifTrue: [ { each } ]
				  ifFalse: [ self presentersIn: each ] ]
]

{ #category : 'tests - complete' }
CBSeriesPresenterTest >> testCheckingCompleteMarksTheSeries [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: gaston1 series.
	presenter completeCheckBox state: true.
	self assert: gaston1 series isComplete.
	self assert: presenter completeCheckBox state.
	self assert: (presenter displayedLines anySatisfy: [ :each | each isPlaceholder not ]).
	presenter completeCheckBox state: false.
	self deny: gaston1 series isComplete
]

{ #category : 'tests - editor' }
CBSeriesPresenterTest >> testCheckingShowsTheEditorBesideTheAlbums [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	presenter editorCheckBox state: true.
	self assert: presenter isShowingEditor.
	self assert: ((self presentersIn: presenter layout) includes: presenter editor).
	self assert: ((self presentersIn: presenter layout) includes: presenter albumList)
]

{ #category : 'tests - complete' }
CBSeriesPresenterTest >> testCompleteCheckBoxShowsTheSelectedSeries [

	| presenter |
	asterix isComplete: true.
	presenter := CBSeriesPresenter newApplication: app.
	self deny: presenter completeCheckBox isEnabled.
	presenter selectSeries: asterix.
	self assert: presenter completeCheckBox isEnabled.
	self assert: presenter completeCheckBox state.
	presenter selectSeries: gaston1 series.
	self deny: presenter completeCheckBox state
]

{ #category : 'tests - editor' }
CBSeriesPresenterTest >> testEditorIsHiddenByDefault [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	self deny: presenter isShowingEditor.
	self deny: ((self presentersIn: presenter layout) includes: presenter editor)
]

{ #category : 'tests' }
CBSeriesPresenterTest >> testListsSeriesFiltered [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	self assert: presenter displayedSeries asArray equals: {
			asterix.
			gaston }.
	presenter filterSeries: 'aste'.
	self assert: presenter displayedSeries asArray equals: { asterix }
]

{ #category : 'tests' }
CBSeriesPresenterTest >> testNoSelectionShowsNothing [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	self assert: presenter displayedLines isEmpty.
	self assert: presenter summaryText equals: ''
]

{ #category : 'tests' }
CBSeriesPresenterTest >> testRefreshKeepsSelectionAndShowsNewAlbum [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: gaston.
	self assert: presenter summaryText equals: 'No missing number'.
	self
		addAlbumIn: gaston
		number: 3
		title: 'Les gaffes d''un gars gonflé'
		authors: #(  ).
	app announceChange.
	self assert: presenter summaryText equals: 'Missing: 2'.
	self assert: presenter displayedLines size equals: 3
]

{ #category : 'tests - editor' }
CBSeriesPresenterTest >> testSaveEditedAlbum [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	presenter editorCheckBox state: true.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	presenter editor titleField text: 'Astérix gladiateur (édition 2)'.
	presenter saveEditedAlbum.
	self assert: asterix4 title equals: 'Astérix gladiateur (édition 2)'.
	self assert: (presenter displayedLines anySatisfy: [ :each | each label = '4 - Astérix gladiateur (édition 2)' ])
]

{ #category : 'tests - editor' }
CBSeriesPresenterTest >> testSaveIsDisabledUntilAnAlbumIsSelected [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	self deny: presenter saveButton isEnabled.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	self assert: presenter saveButton isEnabled
]

{ #category : 'tests' }
CBSeriesPresenterTest >> testSelectSeriesShowsGapsAndUnnumbered [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	self
		assert: (presenter displayedLines collect: [ :each | each label ]) asArray
		equals: #( '1 - Astérix le Gaulois' '— 2–3 missing —' '4 - Astérix gladiateur' '— 5–8 missing —' '9 - Astérix et les Normands'
			   '— unnumbered —' 'Le Livre d''Astérix le Gaulois' ).
	self assert: presenter summaryText equals: 'Missing: 2–3, 5–8'
]

{ #category : 'tests - editor' }
CBSeriesPresenterTest >> testSelectingAPlaceholderKeepsTheEditedAlbum [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	presenter albumList selectIndex: 2.
	self assert: presenter albumList selectedItem isPlaceholder.
	self assert: presenter editor album identicalTo: asterix4
]

{ #category : 'tests - editor' }
CBSeriesPresenterTest >> testSelectingAnAlbumFillsTheEditor [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	presenter editorCheckBox state: true.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	self assert: presenter editor album identicalTo: asterix4.
	self deny: presenter editor isNew.
	self assert: presenter editor titleField text equals: 'Astérix gladiateur'.
	self assert: presenter editor seriesField text equals: 'Astérix'
]

{ #category : 'tests - editor' }
CBSeriesPresenterTest >> testSelectingAnotherSeriesEditsItsFirstAlbum [

	| presenter firstLine |
	presenter := CBSeriesPresenter newApplication: app.
	presenter editorCheckBox state: true.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	presenter selectSeries: gaston1 series.
	firstLine := presenter displayedLines detect: [ :each | each isPlaceholder not ].
	self assert: presenter albumList selectedItem identicalTo: firstLine.
	firstLine withAlbumDo: [ :album | self assert: presenter editor album identicalTo: album ].
	self assert: presenter editor album series identicalTo: gaston1 series
]

{ #category : 'tests - complete' }
CBSeriesPresenterTest >> testShowingASeriesDoesNotChangeIt [

	| presenter changes |
	changes := 0.
	app whenLibraryChangedDo: [ changes := changes + 1 ] for: self.
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter selectSeries: gaston1 series.
	app unsubscribe: self.
	self assert: changes equals: 0
]

{ #category : 'tests - editor' }
CBSeriesPresenterTest >> testUncheckingHidesTheEditor [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	presenter editorCheckBox state: true.
	presenter editorCheckBox state: false.
	self deny: presenter isShowingEditor.
	self deny: ((self presentersIn: presenter layout) includes: presenter editor).
	self assert: ((self presentersIn: presenter layout) includes: presenter albumList)
]
