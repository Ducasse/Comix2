"
I test `CBAuthorsPresenter` without opening it: listing and filtering the authors, showing suspected duplicates, renaming and merging through the application with confirmation, and removing unused authors.
setUp adds to the library of `CBComixUITestCase` a Gaston album by 'Franquyn', a typo of Franquin.
"
Class {
	#name : 'CBAuthorsPresenterTest',
	#superclass : 'CBComixUITestCase',
	#instVars : [
		'authors',
		'typo'
	],
	#category : 'CBComix-UI-Tests-Tests',
	#package : 'CBComix-UI-Tests',
	#tag : 'Tests'
}

{ #category : 'helpers' }
CBAuthorsPresenterTest >> displayedNames [

	^ authors displayedAuthors collect: [ :each | each name ] as: Array
]

{ #category : 'running' }
CBAuthorsPresenterTest >> setUp [

	super setUp.
	self
		addAlbumIn: gaston
		number: 2
		title: 'Gala de gaffes'
		authors: #( 'Franquyn' ).
	typo := library authorNamed: 'Franquyn'.
	authors := CBAuthorsPresenter newApplication: app
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testAlbumCounts [

	self assert: (authors albumCountOf: (library authorNamed: 'Uderzo')) equals: 4.
	self assert: (authors albumCountOf: typo) equals: 1
]

{ #category : 'tests - remove' }
CBAuthorsPresenterTest >> testAuthorMenuIsEmptyWithoutSelection [

	authors table unselectAll.
	self assertEmpty: authors authorMenu menuGroups first menuItems
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testFieldsShowTheMostUsedSelectedAuthor [

	| franquin |
	franquin := library authorNamed: 'Franquin'.
	library renameAuthor: franquin lastName: 'Franquin' firstName: 'André'.
	authors refresh.
	authors table selectItems: {
			franquin.
			(library authorNamed: 'Goscinny') }.
	self assert: authors lastNameField text equals: 'Goscinny'.
	self assert: authors firstNameField text equals: 'André'.
	authors table selectItems: {
			(library authorNamed: 'Goscinny').
			franquin }.
	self assert: authors lastNameField text equals: 'Goscinny'
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testFilterIgnoresCaseAndAccents [

	authors filterField text: 'FRANQU'.
	self assert: self displayedNames equals: #( 'Franquin' 'Franquyn' )
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testListsAllAuthorsByName [

	self assert: self displayedNames equals: #( 'Franquin' 'Franquyn' 'Goscinny' 'Uderzo' )
]

{ #category : 'tests - remove' }
CBAuthorsPresenterTest >> testRemoveKeepsTheAuthorWhenNotConfirmed [

	app confirmAnswer: false.
	authors table selectItems: { typo }.
	authors removeSelectedAuthors.
	self assert: (library hasAuthorNamed: 'Franquyn').
	self denyEmpty: (library albumsOfAuthor: typo)
]

{ #category : 'tests - remove' }
CBAuthorsPresenterTest >> testRemoveMenuRemovesTheSelectedAuthors [

	| item album |
	album := (library albumsOfAuthor: typo) anyOne.
	authors table selectItems: { typo }.
	item := authors authorMenu menuGroups first menuItems detect: [ :each | each name = 'Remove author' ].
	item performMenuActionWith: nil.
	self deny: (library hasAuthorNamed: 'Franquyn').
	self deny: (album authors includes: typo).
	self deny: (authors displayedAuthors includes: typo).
	self assert: (app messages last includesSubstring: 'Franquyn')
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testRemoveUnusedAuthors [

	library authorNamed: 'Nobody'.
	authors refresh.
	self assert: (self displayedNames includes: 'Nobody').
	authors removeUnusedAuthors.
	self deny: (self displayedNames includes: 'Nobody').
	self assert: app messages last equals: 'Remove 1 author of no album?'
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testRenameDeclinedChangesNothing [

	app confirmAnswer: false.
	authors selectAuthor: typo.
	authors lastNameField text: 'Franquin'.
	authors renameSelectedAuthors.
	self assert: typo name equals: 'Franquyn'.
	self assert: (library hasAuthorNamed: 'Franquyn')
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testRenameFixesTheTypoInAllItsAlbums [

	| album |
	album := (library albumsOfAuthor: typo) first.
	authors selectAuthor: typo.
	authors lastNameField text: 'Franquin'.
	authors firstNameField text: 'André'.
	authors renameSelectedAuthors.
	self assert: album authors first name equals: 'Franquin, André'.
	self assert: app messages last equals: 'Rename 1 author (1 album) as ''Franquin, André''?'.
	self assert: self displayedNames equals: #( 'Franquin' 'Franquin, André' 'Goscinny' 'Uderzo' )
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testRenameSeveralMergesThem [

	| franquin |
	franquin := library authorNamed: 'Franquin'.
	authors table selectItems: {
			franquin.
			typo }.
	authors lastNameField text: 'Franquin'.
	authors firstNameField text: ''.
	authors renameSelectedAuthors.
	self assert: (library albumsOfAuthor: franquin) size equals: 2.
	self deny: (library hasAuthorNamed: 'Franquyn').
	self assert: self displayedNames equals: #( 'Franquin' 'Goscinny' 'Uderzo' )
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testRenameWithEmptyLastNameChangesNothing [

	authors selectAuthor: typo.
	authors lastNameField text: '  '.
	authors renameSelectedAuthors.
	self assert: typo name equals: 'Franquyn'.
	self assertEmpty: app messages
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testSelectingAnAuthorFillsTheFieldsAndAlbums [

	authors selectAuthor: typo.
	self assert: authors lastNameField text equals: 'Franquyn'.
	self assert: authors firstNameField text equals: ''.
	self assert: authors displayedAlbums asArray equals: (library albumsOfAuthor: typo) asArray
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testSelectingSeveralAuthorsShowsThemAll [

	authors table selectItems: {
			(library authorNamed: 'Franquin').
			typo }.
	self
		assert: (authors selectedAuthorsList items collect: [ :each | authors labelOfSelectedAuthor: each ] as: Array)
		equals: #( 'Franquin (1 album)' 'Franquyn (1 album)' )
]

{ #category : 'tests' }
CBAuthorsPresenterTest >> testSuspectedDuplicatesOnly [

	authors duplicatesCheckBox state: true.
	self assert: self displayedNames equals: #( 'Franquin' 'Franquyn' )
]
