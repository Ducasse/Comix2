"
I am the preferences dialog of `CBComixApplication`: the folder keeping the versions of its library, typed or chosen with a folder dialog.

## Examples

```
CBPreferencesPresenter exampleSample
```

## Design Rationale

- Save changes the folder through `CBComixApplication>>libraryFolder:`, which loads the latest version of the new folder, remembers it in the preferences file and refreshes the windows. Cancel changes nothing.
- A folder chosen in the dialog is kept as a `FileReference` while its path is shown, so that it is not rebuilt from the text; an unchanged path keeps the current folder and reloads nothing.

## Usage

`CBComixApplication>>openPreferences` creates me and opens me as a modal dialog; the Preferences… entry of the Comix world menu opens me on `CBComixApplication default`. A dialog is used once.
"
Class {
	#name : 'CBPreferencesPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'folderInput',
		'chooseFolderButton',
		'chosenFolder'
	],
	#category : 'CBComix-UI-Presenters',
	#package : 'CBComix-UI',
	#tag : 'Presenters'
}

{ #category : 'examples' }
CBPreferencesPresenter class >> exampleSample [
	"Open the preferences as a non modal dialog"

	<example>
	^ self instanceSample openDialog
]

{ #category : 'instances' }
CBPreferencesPresenter class >> instanceSample [
	"Preferences of an application on the sample library, which keeps no folder yet"

	<sampleInstance>
	^ self newApplication: CBComixApplication instanceSample
]

{ #category : 'actions' }
CBPreferencesPresenter >> accept [
	"Make the application work on the selected folder, when it is another one"

	| folder |
	folder := self selectedFolder.
	(folder isNil or: [ folder = self application libraryFolder ]) ifTrue: [ ^ self ].
	self application libraryFolder: folder
]

{ #category : 'actions' }
CBPreferencesPresenter >> chooseFolder [
	"Let the user choose the library folder in a folder dialog"

	| start |
	start := self typedFolder.
	start exists ifFalse: [ start := FileLocator documents asFileReference ].
	StOpenDirectoryPresenter new
		application: self application;
		title: 'Choose the library folder';
		openFolder: start;
		okAction: [ :directory | self folderChosen: directory ];
		openModal
]

{ #category : 'initialization' }
CBPreferencesPresenter >> connectPresenters [

	chooseFolderButton action: [ self chooseFolder ]
]

{ #category : 'layout' }
CBPreferencesPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: 'Library folder (one BD.<number>.xml version per session and day)' expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 4;
				   add: folderInput;
				   add: chooseFolderButton expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'actions' }
CBPreferencesPresenter >> folderChosen: aDirectory [

	chosenFolder := aDirectory.
	folderInput text: aDirectory fullName
]

{ #category : 'accessing' }
CBPreferencesPresenter >> folderInput [

	^ folderInput
]

{ #category : 'initialization' }
CBPreferencesPresenter >> initializeDialogWindow: aDialogWindowPresenter [

	aDialogWindowPresenter
		title: 'Comix preferences';
		initialExtent: 560 @ 150;
		addButton: 'Cancel' do: [ :dialog | dialog close ];
		addDefaultButton: 'Save' do: [ :dialog |
				self accept.
				dialog close ]
]

{ #category : 'initialization' }
CBPreferencesPresenter >> initializePresenters [

	folderInput := self newTextInput
		               placeholder: 'Folder of the library versions';
		               yourself.
	chooseFolderButton := self newButton
		                      label: 'Choose…';
		                      help: 'Choose the folder of the library versions';
		                      yourself.
	folderInput text: (self application libraryFolder ifNil: [ '' ] ifNotNil: [ :folder | folder fullName ])
]

{ #category : 'accessing' }
CBPreferencesPresenter >> selectedFolder [
	"Answer the folder to use: the chosen one while its path is shown, the current one when the path is unchanged, else the typed one; nil when the path is empty"

	| path current |
	path := folderInput text asString trimBoth.
	path ifEmpty: [ ^ nil ].
	(chosenFolder isNotNil and: [ path = chosenFolder fullName ]) ifTrue: [ ^ chosenFolder ].
	current := self application libraryFolder.
	(current isNotNil and: [ path = current fullName ]) ifTrue: [ ^ current ].
	^ self typedFolder
]

{ #category : 'accessing' }
CBPreferencesPresenter >> typedFolder [
	"Answer the folder whose path is typed in the folder field"

	^ folderInput text asString trimBoth asFileReference
]
