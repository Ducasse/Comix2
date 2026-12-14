"
I am the modal album editor, used both to enter new albums (entry mode) and to edit an existing one.

My fields complete series, publisher and author names from the registries of the library, ignoring case and accents. Save asks before creating a series, publisher or author that does not exist yet, and requires a series. In entry mode, ""Save & next"" saves and prepares the next album of the same run: it keeps series, publisher, authors and original, increments the number and clears the rest.

## Examples

```
CBAlbumEditorPresenter exampleEditing
CBAlbumEditorPresenter exampleNewAlbum
```

## Design Rationale

- I hold the edited values in my fields only: the album is untouched until Save, so Cancel needs no undo.
- I do not change the library myself: `save` hands over to my application (`CBComixApplication>>createAlbumFrom:` or `saveAlbum:from:`), which calls back `applyTo:` to copy my values into the album.
- Confirming new names avoids duplicates created by a typo, since registries are keyed by the exact name.

## Usage

`CBComixApplication>>newAlbumEditor` (entry mode, `beNewAlbum`) and `CBComixApplication>>editorOn:` (`edit:`) create me; `openNewAlbumEditor` and `openEditorOn:` open me as a modal dialog. They are reached from the lookup window (New album button, double click), the series window (double click) and the world menu. An editor is used for one dialog.

## Implementation Notes

- An author typed in the author field but not added yet is added when saving (`addPendingAuthor`).
- `integerFrom:` keeps only the digits of a number field: text without digits means 0, unknown.
"
Class {
	#name : 'CBAlbumEditorPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'album',
		'isNew',
		'titleField',
		'numberField',
		'yearField',
		'originalCheckBox',
		'notesText',
		'seriesField',
		'publisherField',
		'authorField',
		'authorList',
		'addAuthorButton',
		'removeAuthorButton',
		'entryLabel'
	],
	#category : 'CBComix-UI-Presenters',
	#package : 'CBComix-UI',
	#tag : 'Presenters'
}

{ #category : 'examples' }
CBAlbumEditorPresenter class >> exampleEditing [
	"Open the editor on an existing album, as a non modal dialog."

	<example>
	^ self instanceEditing openDialog
]

{ #category : 'examples' }
CBAlbumEditorPresenter class >> exampleNewAlbum [
	"Open the editor in entry mode, with its 'Save & next' button, as a non modal dialog."

	<example>
	^ self instanceNewAlbum openDialog
]

{ #category : 'instances' }
CBAlbumEditorPresenter class >> instanceEditing [
	"An editor on Astérix 1 of the sample library."

	<sampleInstance>
	| app |
	app := CBComixApplication instanceSample.
	^ (self newApplication: app)
		  edit: (app library owned detect: [ :each | each number = 1 ] ifNone: [ CBAlbum new ]);
		  yourself
]

{ #category : 'instances' }
CBAlbumEditorPresenter class >> instanceNewAlbum [
	"An editor in entry mode on the sample library."

	<sampleInstance>
	^ (self newApplication: CBComixApplication instanceSample)
		  beNewAlbum;
		  yourself
]

{ #category : 'parsing' }
CBAlbumEditorPresenter class >> integerFrom: aString [
	"Answer the number written in aString, 0 (unknown) when there is none."

	| digits |
	digits := aString select: [ :each | each isDigit ].
	^ digits ifEmpty: [ 0 ] ifNotEmpty: [ digits asNumber ]
]

{ #category : 'authors' }
CBAlbumEditorPresenter >> addPendingAuthor [
	"Move the name typed in the author field to the author list."

	| name |
	name := authorField text asString trimBoth.
	name ifEmpty: [ ^ self ].
	(self authorNames includes: name) ifFalse: [ authorList items: (self authorNames copyWith: name) ].
	authorField text: ''
]

{ #category : 'accessing' }
CBAlbumEditorPresenter >> album [

	^ album
]

{ #category : 'saving' }
CBAlbumEditorPresenter >> applyTo: anAlbum [
	"Copy my field values into anAlbum, resolving names through the library registries."

	| publisherName |
	publisherName := publisherField text asString trimBoth.
	anAlbum
		title: titleField text asString trimBoth;
		number: (self class integerFrom: numberField text asString);
		year: (self class integerFrom: yearField text asString);
		isOriginal: originalCheckBox state;
		notes: notesText text asString;
		series: (self library seriesNamed: seriesField text asString);
		publisher: (publisherName ifEmpty: [ self library unknownPublisher ] ifNotEmpty: [ self library publisherNamed: publisherName ]);
		authors: (self authorNames collect: [ :each | self library authorNamed: each ])
]

{ #category : 'accessing - presenters' }
CBAlbumEditorPresenter >> authorField [

	^ authorField
]

{ #category : 'accessing - presenters' }
CBAlbumEditorPresenter >> authorList [

	^ authorList
]

{ #category : 'authors' }
CBAlbumEditorPresenter >> authorNames [

	^ authorList items asArray
]

{ #category : 'modes' }
CBAlbumEditorPresenter >> beNewAlbum [

	album := CBAlbum new.
	isNew := true.
	self loadFrom: album.
	self updateEntryLabel
]

{ #category : 'initialization' }
CBAlbumEditorPresenter >> completionOn: aBlock [
	"Complete with the names of the entities answered by aBlock, ignoring case and accents."

	^ EntryCompletion new
		  dataSourceBlock: [ :text | (aBlock value collect: [ :each | each name ]) asArray sort ];
		  filterBlock: [ :name :text |
			  text notEmpty and: [ (CBLibrary searchNormalize: name) includesSubstring: (CBLibrary searchNormalize: text asString) ] ];
		  yourself
]

{ #category : 'saving' }
CBAlbumEditorPresenter >> confirmNewNames [
	"Ask before creating new registry entries, so that a typo does not create a duplicate."

	| names |
	names := self newNames.
	names ifEmpty: [ ^ true ].
	^ self application confirm: 'Create new ' , (', ' join: names) , '?'
]

{ #category : 'initialization' }
CBAlbumEditorPresenter >> connectPresenters [

	addAuthorButton action: [ self addPendingAuthor ].
	authorField whenSubmitDo: [ :text | self addPendingAuthor ].
	removeAuthorButton action: [ authorList selectedItems do: [ :each | self removeAuthorNamed: each ] ]
]

{ #category : 'layout' }
CBAlbumEditorPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (self row: 'Series' with: seriesField) expand: false;
		  add: (self row: 'Number' with: numberField) expand: false;
		  add: (self row: 'Title' with: titleField) expand: false;
		  add: (self row: 'Year' with: yearField) expand: false;
		  add: (self row: 'Publisher' with: publisherField) expand: false;
		  add: (self row: 'Authors' with: (SpBoxLayout newLeftToRight
						    spacing: 4;
						    add: authorField;
						    add: addAuthorButton expand: false;
						    add: removeAuthorButton expand: false;
						    yourself))
		  expand: false;
		  add: (self row: '' with: authorList) height: 80;
		  add: (self row: '' with: originalCheckBox) expand: false;
		  add: (self row: 'Notes' with: notesText) height: 80;
		  add: entryLabel expand: false;
		  yourself
]

{ #category : 'modes' }
CBAlbumEditorPresenter >> edit: anAlbum [

	album := anAlbum.
	isNew := false.
	self loadFrom: anAlbum.
	self updateEntryLabel
]

{ #category : 'initialization' }
CBAlbumEditorPresenter >> initializeDialogWindow: aDialogWindowPresenter [

	isNew ifTrue: [ aDialogWindowPresenter addButton: 'Save & next' do: [ :dialog | self saveAndNext ] ].
	aDialogWindowPresenter
		addButton: 'Cancel' do: [ :dialog | dialog close ];
		addDefaultButton: 'Save' do: [ :dialog | self save ifTrue: [ dialog close ] ]
]

{ #category : 'initialization' }
CBAlbumEditorPresenter >> initializePresenters [

	album := CBAlbum new.
	isNew := true.
	titleField := self newTextInput.
	numberField := self newTextInput.
	yearField := self newTextInput.
	originalCheckBox := self newCheckBox
		                    label: 'Original edition';
		                    state: true;
		                    yourself.
	notesText := self newText.
	seriesField := self newTextInput
		               entryCompletion: (self completionOn: [ self library allSeries ]);
		               yourself.
	publisherField := self newTextInput
		                  placeholder: 'unknown';
		                  entryCompletion: (self completionOn: [ self library allPublishers ]);
		                  yourself.
	authorField := self newTextInput
		               entryCompletion: (self completionOn: [ self library allAuthors ]);
		               yourself.
	authorList := self newList.
	addAuthorButton := self newButton
		                   label: 'Add';
		                   yourself.
	removeAuthorButton := self newButton
		                      label: 'Remove';
		                      yourself.
	entryLabel := self newLabel
]

{ #category : 'initialization' }
CBAlbumEditorPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: (isNew
				 ifTrue: [ 'New album' ]
				 ifFalse: [ 'Edit album' ]);
		initialExtent: 550 @ 500
]

{ #category : 'testing' }
CBAlbumEditorPresenter >> isNew [

	^ isNew
]

{ #category : 'accessing' }
CBAlbumEditorPresenter >> library [

	^ self application library
]

{ #category : 'private' }
CBAlbumEditorPresenter >> loadFrom: anAlbum [
	"Copy the values of anAlbum into my fields. A fresh album has no series yet."

	titleField text: anAlbum title.
	numberField text: (CBLookupPresenter numberText: anAlbum number).
	yearField text: (CBLookupPresenter numberText: anAlbum year).
	originalCheckBox state: anAlbum isOriginal.
	notesText text: anAlbum notes.
	seriesField text: (isNew
			 ifTrue: [ '' ]
			 ifFalse: [ anAlbum series name ]).
	publisherField text: anAlbum publisher name.
	authorField text: ''.
	authorList items: (anAlbum authors collect: [ :each | each name ]) asOrderedCollection
]

{ #category : 'saving' }
CBAlbumEditorPresenter >> newNames [
	"Answer descriptions of the series, publisher and authors that do not exist yet in the library."

	| names seriesName publisherName |
	names := OrderedCollection new.
	seriesName := seriesField text asString trimBoth.
	(self library hasSeriesNamed: seriesName) ifFalse: [ names add: 'series ''' , seriesName , '''' ].
	publisherName := publisherField text asString trimBoth.
	(publisherName notEmpty and: [ (self library hasPublisherNamed: publisherName) not ]) ifTrue: [
		names add: 'publisher ''' , publisherName , '''' ].
	self authorNames do: [ :each | (self library hasAuthorNamed: each) ifFalse: [ names add: 'author ''' , each , '''' ] ].
	^ names asArray
]

{ #category : 'accessing - presenters' }
CBAlbumEditorPresenter >> notesText [

	^ notesText
]

{ #category : 'accessing - presenters' }
CBAlbumEditorPresenter >> numberField [

	^ numberField
]

{ #category : 'accessing - presenters' }
CBAlbumEditorPresenter >> originalCheckBox [

	^ originalCheckBox
]

{ #category : 'accessing - presenters' }
CBAlbumEditorPresenter >> publisherField [

	^ publisherField
]

{ #category : 'authors' }
CBAlbumEditorPresenter >> removeAuthorNamed: aString [

	authorList items: (self authorNames copyWithout: aString)
]

{ #category : 'layout' }
CBAlbumEditorPresenter >> row: aString with: aPresenterOrLayout [

	^ SpBoxLayout newLeftToRight
		  spacing: 4;
		  add: (self newLabel
				   label: aString;
				   yourself)
		  width: 80;
		  add: aPresenterOrLayout;
		  yourself
]

{ #category : 'saving' }
CBAlbumEditorPresenter >> save [
	"Save through the application. Answer false when nothing was saved."

	self addPendingAuthor.
	seriesField text asString trimBoth ifEmpty: [
			self application inform: 'A series is required.'.
			^ false ].
	self confirmNewNames ifFalse: [ ^ false ].
	isNew
		ifTrue: [ album := self application createAlbumFrom: self ]
		ifFalse: [ self application saveAlbum: album from: self ].
	^ true
]

{ #category : 'saving' }
CBAlbumEditorPresenter >> saveAndNext [
	"Save, then prepare the next album of the same run: keep series, publisher, authors and original, increment the number."

	| next |
	self save ifFalse: [ ^ false ].
	next := album hasNumber
		        ifTrue: [ (album number + 1) printString ]
		        ifFalse: [ '' ].
	album := CBAlbum new.
	isNew := true.
	titleField text: ''.
	numberField text: next.
	yearField text: ''.
	notesText text: ''.
	self updateEntryLabel.
	^ true
]

{ #category : 'accessing - presenters' }
CBAlbumEditorPresenter >> seriesField [

	^ seriesField
]

{ #category : 'accessing - presenters' }
CBAlbumEditorPresenter >> titleField [

	^ titleField
]

{ #category : 'private' }
CBAlbumEditorPresenter >> updateEntryLabel [

	entryLabel label: (isNew
			 ifTrue: [ 'Entry #' , self library nextEntryNumber printString , ' — ' , Date today printString ]
			 ifFalse: [ 'Entry #' , album entryNumber printString , ' — ' , album entryDate printString ])
]

{ #category : 'accessing - presenters' }
CBAlbumEditorPresenter >> yearField [

	^ yearField
]
