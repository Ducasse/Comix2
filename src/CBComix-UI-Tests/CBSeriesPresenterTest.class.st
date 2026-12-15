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

{ #category : 'tests - new album' }
CBSeriesPresenterTest >> testAlbumMenuCreatesAnAlbumLikeTheClickedOne [

	| presenter item |
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	item := presenter albumMenu menuGroups first menuItems first.
	self assert: item name equals: 'New album in this series'.
	item performMenuActionWith: nil.
	self assert: presenter editor album number equals: 10.
	self assert: presenter editor album authors first identicalTo: asterix4 authors first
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

{ #category : 'tests - new album' }
CBSeriesPresenterTest >> testCloneMenuCopiesTheClickedAlbum [

	| presenter item clone size |
	size := asterix albums size.
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	item := presenter albumMenu menuGroups first menuItems detect: [ :each | each name = 'Clone album' ].
	item performMenuActionWith: nil.
	clone := presenter editor album.
	self assert: asterix albums size equals: size + 1.
	self deny: clone identicalTo: asterix4.
	self assert: clone number equals: 4.
	self assert: clone title equals: 'Astérix gladiateur'.
	self assert: clone year equals: asterix4 year.
	self assert: clone authors first identicalTo: asterix4 authors first.
	self deny: presenter editor isNew.
	self assert: (presenter albumList selectedItem hasAlbum: clone)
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

{ #category : 'tests - new album' }
CBSeriesPresenterTest >> testMenusAreEmptyWithoutSeries [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	self assertEmpty: presenter seriesMenu menuGroups first menuItems.
	self assertEmpty: presenter albumMenu menuGroups first menuItems
]

{ #category : 'tests - new album' }
CBSeriesPresenterTest >> testNewAlbumFollowsTheSelectedAlbum [

	| presenter added size |
	size := asterix albums size.
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	presenter newAlbumInSelectedSeries.
	added := presenter editor album.
	self assert: asterix albums size equals: size + 1.
	self assert: (asterix albums includes: added).
	self assert: added number equals: 10.
	self assert: added authors first identicalTo: asterix4 authors first.
	self assert: added publisher identicalTo: asterix4 publisher.
	self assert: presenter isShowingEditor.
	self deny: presenter editor isNew.
	self assert: presenter editor numberField text equals: '10'.
	self assertEmpty: presenter editor titleField text.
	self assert: (presenter albumList selectedItem hasAlbum: added)
]

{ #category : 'tests - new album' }
CBSeriesPresenterTest >> testNoCloneOnAMissingNumberLine [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter albumList selectIndex: 2.
	self assert: presenter albumList selectedItem isPlaceholder.
	self deny: ((presenter albumMenu menuGroups first menuItems collect: [ :each | each name ]) includes: 'Clone album')
]

{ #category : 'tests - remove' }
CBSeriesPresenterTest >> testNoRemoveOnAMissingNumberLine [

	| presenter |
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter albumList selectIndex: 2.
	self deny: ((presenter albumMenu menuGroups first menuItems collect: [ :each | each name ]) includes: 'Remove album')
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

{ #category : 'tests - remove' }
CBSeriesPresenterTest >> testRemoveMenuKeepsTheAlbumWhenNotConfirmed [

	| presenter size |
	size := asterix albums size.
	app confirmAnswer: false.
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	presenter removeSelectedAlbum.
	self assert: asterix albums size equals: size.
	self assert: (asterix albums includes: asterix4)
]

{ #category : 'tests - remove' }
CBSeriesPresenterTest >> testRemoveMenuRemovesTheClickedAlbum [

	| presenter item size |
	size := asterix albums size.
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	item := presenter albumMenu menuGroups first menuItems detect: [ :each | each name = 'Remove album' ].
	item performMenuActionWith: nil.
	self assert: asterix albums size equals: size - 1.
	self deny: (asterix albums includes: asterix4).
	presenter displayedLines do: [ :each | self deny: (each hasAlbum: asterix4) ]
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

{ #category : 'tests - new album' }
CBSeriesPresenterTest >> testSavingACloneAddsASecondAlbum [

	| presenter clone |
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	presenter cloneSelectedAlbum.
	clone := presenter editor album.
	presenter editor yearField text: '2020'.
	self assert: presenter saveEditedAlbum.
	self assert: clone year equals: 2020.
	self deny: asterix4 year equals: 2020
]

{ #category : 'tests - new album' }
CBSeriesPresenterTest >> testSavingTheNewAlbumAddsItToTheSeries [

	| presenter added |
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter selectAlbum: asterix4.
	presenter newAlbumInSelectedSeries.
	added := presenter editor album.
	presenter editor titleField text: 'La Zizanie'.
	self assert: presenter saveEditedAlbum.
	self assert: added title equals: 'La Zizanie'.
	self assert: presenter editor album identicalTo: added.
	self assert: (presenter albumList selectedItem hasAlbum: added)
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

{ #category : 'tests - new album' }
CBSeriesPresenterTest >> testSeriesMenuCreatesAnAlbumLikeTheLastOne [

	| presenter item last |
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	last := asterix sortedAlbums last.
	item := presenter seriesMenu menuGroups first menuItems first.
	self assert: item name equals: 'New album in this series'.
	item performMenuActionWith: nil.
	self assert: presenter editor album series identicalTo: asterix.
	self assert: (presenter editor album authors asArray collect: #name) equals: (last authors asArray collect: #name)
]

{ #category : 'tests - remove' }
CBSeriesPresenterTest >> testSeriesMenuKeepsTheSeriesWhenNotConfirmed [

	| presenter |
	app confirmAnswer: false.
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	presenter removeSelectedSeries.
	self assert: (library hasSeriesNamed: 'Astérix').
	self assert: (library owned albums includes: asterix4)
]

{ #category : 'tests - remove' }
CBSeriesPresenterTest >> testSeriesMenuRemovesTheSeries [

	| presenter item |
	presenter := CBSeriesPresenter newApplication: app.
	presenter selectSeries: asterix.
	item := presenter seriesMenu menuGroups first menuItems detect: [ :each | each name = 'Remove series' ].
	item performMenuActionWith: nil.
	self deny: (library hasSeriesNamed: 'Astérix').
	self deny: (library owned albums includes: asterix4).
	self deny: (presenter displayedSeries includes: asterix).
	self
		assert: (app messages anySatisfy: [ :each | each includesSubstring: 'Astérix' ])
		description: 'the confirmation names the series'
]

{ #category : 'tests - selection' }
CBSeriesPresenterTest >> testSeriesPresenterOnAnAlbumSelectsItsSeriesAndIt [

	| presenter |
	presenter := app seriesPresenterOn: asterix4.
	self assert: presenter selectedSeries identicalTo: asterix.
	self assert: (presenter albumList selectedItem hasAlbum: asterix4)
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
