"
I test `CBAlbumEditorPresenter` without opening it: loading an album, the author list, confirmation of new names, the required series, Save & next, and that Cancel leaves the album untouched.
"
Class {
	#name : 'CBAlbumEditorPresenterTest',
	#superclass : 'CBComixUITestCase',
	#category : 'CBComix-UI-Tests-Tests',
	#package : 'CBComix-UI-Tests',
	#tag : 'Tests'
}

{ #category : 'tests - authors' }
CBAlbumEditorPresenterTest >> testAddingAKnownNameAddsTheRegisteredAuthor [

	| editor |
	editor := app newAlbumEditor.
	editor authorField text: ' goscinny '.
	editor addPendingAuthor.
	self assert: editor authors asArray equals: { (library authorNamed: 'Goscinny') }
]

{ #category : 'tests - authors' }
CBAlbumEditorPresenterTest >> testAddingANewNameRegistersItOnlyOnSave [

	| editor |
	editor := app newAlbumEditor.
	editor seriesField text: 'Astérix'.
	editor authorField text: 'Abouet ,Marguerite'.
	editor addPendingAuthor.
	self assert: editor authorNames equals: #( 'Abouet, Marguerite' ).
	self deny: (library hasAuthorNamed: 'Abouet, Marguerite').
	self assert: editor save.
	self assert: editor album authors first identicalTo: (library authorNamed: 'Abouet, Marguerite')
]

{ #category : 'tests - authors' }
CBAlbumEditorPresenterTest >> testAddingTheSameAuthorTwiceKeepsOne [

	| editor |
	editor := app editorOn: asterix4.
	editor authorField text: 'GOSCINNY'.
	editor addPendingAuthor.
	self assert: editor authorNames equals: #( 'Goscinny' 'Uderzo' )
]

{ #category : 'tests - authors' }
CBAlbumEditorPresenterTest >> testAuthorListHoldsTheRegisteredAuthors [

	| editor |
	editor := app editorOn: asterix4.
	self assert: editor authors first identicalTo: (library authorNamed: 'Goscinny').
	self assert: editor authors second identicalTo: (library authorNamed: 'Uderzo')
]

{ #category : 'tests - authors' }
CBAlbumEditorPresenterTest >> testAuthorMergedWhileEditingIsReplaced [

	| editor goscinny |
	goscinny := library authorNamed: 'Goscinny'.
	editor := app editorOn: asterix4.
	app renameAuthors: { (library authorNamed: 'Uderzo') } lastName: 'Goscinny' firstName: ''.
	self assert: editor authors asArray equals: { goscinny }.
	self assert: editor save.
	self assert: asterix4 authors asArray equals: { goscinny }.
	self deny: (library hasAuthorNamed: 'Uderzo')
]

{ #category : 'tests - authors' }
CBAlbumEditorPresenterTest >> testAuthorRenamedWhileEditingShowsItsNewName [

	| editor |
	editor := app editorOn: asterix4.
	app renameAuthors: { (library authorNamed: 'Uderzo') } lastName: 'Uderzo' firstName: 'Albert'.
	self assert: editor authorNames equals: #( 'Goscinny' 'Uderzo, Albert' )
]

{ #category : 'tests - authors' }
CBAlbumEditorPresenterTest >> testAuthorToFixIsTheSelectedRegisteredAuthor [

	| editor |
	editor := app editorOn: asterix4.
	self assert: editor authorToFix isNil.
	editor authorList selectItem: (library authorNamed: 'Uderzo').
	self assert: editor authorToFix identicalTo: (library authorNamed: 'Uderzo').
	editor authorField text: 'Nobody'.
	editor addPendingAuthor.
	editor authorList selectItem: editor authors last.
	self assert: editor authorToFix isNil
]

{ #category : 'tests' }
CBAlbumEditorPresenterTest >> testAuthorsAddAndRemove [

	| editor |
	editor := app newAlbumEditor.
	editor authorField text: 'Uderzo'.
	editor addPendingAuthor.
	editor authorField text: 'Uderzo'.
	editor addPendingAuthor.
	self assert: editor authorNames equals: #( 'Uderzo' ).
	self assert: editor authorField text asString equals: ''.
	editor removeAuthorNamed: 'Uderzo'.
	self assert: editor authorNames isEmpty
]

{ #category : 'tests' }
CBAlbumEditorPresenterTest >> testCancelLeavesAlbumUntouched [

	| editor |
	editor := app editorOn: asterix1.
	editor titleField text: 'Changed'.
	self assert: asterix1 title equals: 'Astérix le Gaulois'
]

{ #category : 'tests' }
CBAlbumEditorPresenterTest >> testEditLoadsAlbumValues [

	| editor |
	editor := app editorOn: asterix4.
	self deny: editor isNew.
	self assert: editor seriesField text asString equals: 'Astérix'.
	self assert: editor numberField text asString equals: '4'.
	self assert: editor titleField text asString equals: 'Astérix gladiateur'.
	self assert: editor yearField text asString equals: ''.
	self assert: editor publisherField text asString equals: 'Dargaud'.
	self assert: editor authorNames equals: #( 'Goscinny' 'Uderzo' )
]

{ #category : 'tests' }
CBAlbumEditorPresenterTest >> testEmptyPublisherIsUnknown [

	| editor |
	editor := app newAlbumEditor.
	editor seriesField text: 'Gaston'.
	self assert: editor save.
	self assert: editor album publisher identicalTo: library unknownPublisher
]

{ #category : 'tests' }
CBAlbumEditorPresenterTest >> testIntegerFrom [

	self assert: (CBAlbumEditorPresenter integerFrom: '') equals: 0.
	self assert: (CBAlbumEditorPresenter integerFrom: ' 12 ') equals: 12.
	self assert: (CBAlbumEditorPresenter integerFrom: 'abc') equals: 0
]

{ #category : 'tests' }
CBAlbumEditorPresenterTest >> testLastCreatedAlbumIsKeptAfterSaveAndNext [

	| editor first |
	editor := app newAlbumEditor.
	self assert: editor lastCreatedAlbum isNil.
	editor seriesField text: 'Astérix'.
	editor numberField text: '2'.
	editor titleField text: 'La Serpe d''or'.
	self assert: editor saveAndNext.
	first := library owned albums detect: [ :each | each title = 'La Serpe d''or' ].
	self assert: editor lastCreatedAlbum identicalTo: first.
	editor titleField text: 'Astérix et les Goths'.
	self assert: editor save.
	self assert: editor lastCreatedAlbum identicalTo: editor album.
	self deny: editor lastCreatedAlbum identicalTo: first
]

{ #category : 'tests' }
CBAlbumEditorPresenterTest >> testNewNamesNeedConfirmation [

	| editor |
	editor := app newAlbumEditor.
	editor seriesField text: 'Spirou'.
	editor publisherField text: 'Dupuis'.
	editor authorField text: 'Franquin'.
	app confirmAnswer: false.
	self deny: editor save.
	self assert: app messages first equals: 'Create new series ''Spirou'', publisher ''Dupuis''?'.
	self deny: (library hasSeriesNamed: 'Spirou').
	app confirmAnswer: true.
	self assert: editor save.
	self assert: (library hasSeriesNamed: 'Spirou').
	self assert: editor album publisher name equals: 'Dupuis'.
	self assert: (editor album authors collect: [ :each | each name ]) asArray equals: #( 'Franquin' )
]

{ #category : 'tests' }
CBAlbumEditorPresenterTest >> testSaveAndNextKeepsRunValues [

	| editor first |
	editor := app newAlbumEditor.
	editor seriesField text: 'Astérix'.
	editor publisherField text: 'Dargaud'.
	editor authorField text: 'Goscinny'.
	editor numberField text: '2'.
	editor titleField text: 'La Serpe d''or'.
	editor yearField text: '1962'.
	editor originalCheckBox state: false.
	self assert: editor saveAndNext.
	first := library owned albums detect: [ :each | each title = 'La Serpe d''or' ].
	self assert: first number equals: 2.
	self assert: editor isNew.
	self assert: editor seriesField text asString equals: 'Astérix'.
	self assert: editor publisherField text asString equals: 'Dargaud'.
	self assert: editor authorNames equals: #( 'Goscinny' ).
	self deny: editor originalCheckBox state.
	self assert: editor numberField text asString equals: '3'.
	self assert: editor titleField text asString equals: ''.
	self assert: editor yearField text asString equals: ''.
	editor titleField text: 'Astérix et les Goths'.
	self assert: editor save.
	self assert: editor album number equals: 3.
	self deny: editor album == first
]

{ #category : 'tests' }
CBAlbumEditorPresenterTest >> testSaveEditMovesSeries [

	| editor |
	editor := app editorOn: gaston1.
	editor seriesField text: 'astérix'.
	editor yearField text: '1957'.
	self assert: editor save.
	self assert: gaston1 series identicalTo: asterix.
	self assert: gaston1 year equals: 1957.
	self deny: (gaston albums includes: gaston1).
	self assert: app messages isEmpty
]

{ #category : 'tests - authors' }
CBAlbumEditorPresenterTest >> testSaveKeepsTheAuthorObjects [

	| editor goscinny |
	goscinny := library authorNamed: 'Goscinny'.
	editor := app editorOn: asterix4.
	editor titleField text: 'Astérix gladiateur !'.
	self assert: editor save.
	self assert: asterix4 authors first identicalTo: goscinny.
	self assert: library allAuthors size equals: 3
]

{ #category : 'tests' }
CBAlbumEditorPresenterTest >> testSaveRequiresSeries [

	| editor |
	editor := app newAlbumEditor.
	editor titleField text: 'Sans série'.
	self deny: editor save.
	self assert: library owned size equals: 5.
	self assert: app messages size equals: 1
]

{ #category : 'tests - authors' }
CBAlbumEditorPresenterTest >> testTypingSeveralAuthorsSeparatedByAnd [

	| editor |
	editor := app newAlbumEditor.
	editor authorField text: 'Mignola, Mike and Arcudi, John'.
	editor addPendingAuthor.
	self assert: editor authorNames equals: #( 'Mignola, Mike' 'Arcudi, John' ).
	self assert: (editor authors collect: [ :each | each firstName ] as: Array) equals: #( 'Mike' 'John' )
]
