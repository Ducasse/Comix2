"
I test `CBLookupPresenter` without opening it: sorting, accent and word-order insensitive search, removal and refresh when the library changes.
"
Class {
	#name : 'CBLookupPresenterTest',
	#superclass : 'CBComixUITestCase',
	#category : 'CBComix-UI-Tests-Tests',
	#package : 'CBComix-UI-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
CBLookupPresenterTest >> testNumberAndAuthorsText [

	self assert: (CBLookupPresenter numberText: 0) equals: ''.
	self assert: (CBLookupPresenter numberText: 12) equals: '12'.
	self assert: (CBLookupPresenter authorsText: asterix1) equals: 'Goscinny; Uderzo'.
	asterix1 authors: {
			(library authorNamed: 'Goscinny, René').
			(library authorNamed: 'Uderzo, Albert') }.
	self assert: (CBLookupPresenter authorsText: asterix1) equals: 'Goscinny, René; Uderzo, Albert'
]

{ #category : 'tests' }
CBLookupPresenterTest >> testRefreshesWhenLibraryChanges [

	| lookup |
	lookup := CBLookupPresenter newApplication: app.
	app removeAlbum: gaston1.
	self deny: (lookup displayedAlbums includes: gaston1).
	self assert: lookup countText equals: '4 / 4 albums'
]

{ #category : 'tests' }
CBLookupPresenterTest >> testRemoveSelectedAlbum [

	| lookup |
	lookup := CBLookupPresenter newApplication: app.
	lookup selectAlbum: asterix4.
	lookup removeSelectedAlbum.
	self deny: (library owns: asterix4).
	self deny: (lookup displayedAlbums includes: asterix4)
]

{ #category : 'tests' }
CBLookupPresenterTest >> testSearchIgnoresAccentsAndWordOrder [

	| lookup |
	lookup := CBLookupPresenter newApplication: app.
	lookup searchFor: 'GOSCINNY asterix'.
	self assert: lookup displayedAlbums asArray equals: {
			asterix1.
			asterix4.
			asterix9 }.
	self assert: lookup countText equals: '3 / 5 albums'.
	lookup searchFor: 'franquin'.
	self assert: lookup displayedAlbums asArray equals: { gaston1 }
]

{ #category : 'tests' }
CBLookupPresenterTest >> testShowsAllAlbumsSortedBySeriesThenNumber [

	| lookup |
	lookup := CBLookupPresenter newApplication: app.
	self assert: lookup displayedAlbums asArray equals: {
			asterixHorsSerie.
			asterix1.
			asterix4.
			asterix9.
			gaston1 }.
	self assert: lookup countText equals: '5 / 5 albums'
]
