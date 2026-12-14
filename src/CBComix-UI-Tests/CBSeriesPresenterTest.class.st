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
