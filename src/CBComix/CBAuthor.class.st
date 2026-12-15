"
I represent an author of albums: a last name and a first name, which may be empty (pen names such as Franquin). The two identify me: there is a single author per name in a library, shared by all the albums of this author.

My `name` is written 'Last, First', or 'Last' when I have no first name, as in the XML files; `named:` reads it back. Several names are separated by ' and ' ('Mignola, Mike and Arcudi, John'): `namesIn:` splits them, for the importer and the album editor.

## Examples

```
CBAuthor instanceGoscinny
```

## Design Rationale

- Albums hold authors, never names: fixing the name of an author fixes all its albums at once.
- My names are set through the library (`CBLibrary>>renameAuthor:lastName:firstName:`), because the registry of the library is keyed by my name.
- When I am merged into another author, I remember it (`current`), so that a presenter still holding me (an open album editor) can replace me.

## Usage

1. `CBLibrary>>authorNamed:` and `authorLastName:firstName:` create me the first time a name is used and answer the same instance afterwards (names are compared trimmed and lowercase). `CBXMLImporter>>importAlbum:` and `CBAlbumEditorPresenter>>applyTo:` get authors this way.
2. `CBAlbumEditorPresenter` creates me unregistered (`named:`) for a name typed in the editor; it registers me only when the album is saved.
3. `CBLibrary>>renameAuthor:lastName:firstName:` renames me, and `CBLibrary>>mergeAuthor:into:` replaces me by another author in all the albums; `CBAuthorsPresenter` is the tool doing both.

## Invariants and Assumptions

- A last name never contains a comma: the first comma of a name separates the last name from the first name.
"
Class {
	#name : 'CBAuthor',
	#superclass : 'Object',
	#instVars : [
		'firstName',
		'lastName',
		'mergedInto'
	],
	#category : 'CBComix-Core',
	#package : 'CBComix',
	#tag : 'Core'
}

{ #category : 'instances' }
CBAuthor class >> instanceGoscinny [

	<sampleInstance>
	^ self lastName: 'Goscinny' firstName: 'René'
]

{ #category : 'instance creation' }
CBAuthor class >> lastName: aLastName firstName: aFirstName [

	^ self new
		  setLastName: aLastName firstName: aFirstName;
		  yourself
]

{ #category : 'naming' }
CBAuthor class >> nameOfLastName: aLastName firstName: aFirstName [
	"Answer the name written for these names: 'Last, First', or 'Last' when there is no first name"

	| first |
	first := aFirstName trimBoth.
	^ first ifEmpty: [ aLastName trimBoth ] ifNotEmpty: [
			  '{1}, {2}' format: {
					  aLastName trimBoth.
					  first } ]
]

{ #category : 'instance creation' }
CBAuthor class >> named: aString [
	"Answer an author for a name written 'Last, First', or 'Last' when there is no first name"

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'parsing' }
CBAuthor class >> namesIn: aString [
	"Answer the author names of aString, separated by ' and ': 'Mignola, Mike and Arcudi, John' has two"

	^ ((' and ' split: aString) collect: [ :each | each trimBoth ] as: Array) reject: [ :each | each isEmpty ]
]

{ #category : 'merging' }
CBAuthor >> current [
	"Answer the author standing for me: myself, or the author I was merged into"

	^ mergedInto ifNil: [ self ] ifNotNil: [ :author | author current ]
]

{ #category : 'printing' }
CBAuthor >> displayStringOn: aStream [

	aStream nextPutAll: self name
]

{ #category : 'accessing' }
CBAuthor >> firstName [

	^ firstName
]

{ #category : 'initialization' }
CBAuthor >> initialize [

	super initialize.
	lastName := ''.
	firstName := ''
]

{ #category : 'accessing' }
CBAuthor >> lastName [

	^ lastName
]

{ #category : 'merging' }
CBAuthor >> mergedInto: anAuthor [
	"Only the library merges authors (`CBLibrary>>#mergeAuthor:into:`)"

	mergedInto := anAuthor
]

{ #category : 'accessing' }
CBAuthor >> name [
	"Answer my name as it is written in the files: 'Last, First', or 'Last' when I have no first name"

	^ self class nameOfLastName: lastName firstName: firstName
]

{ #category : 'accessing' }
CBAuthor >> name: aString [
	"Set my names from aString, written 'Last, First' or 'Last'"

	| comma |
	comma := aString indexOf: $,.
	comma = 0
		ifTrue: [ self setLastName: aString firstName: '' ]
		ifFalse: [ self setLastName: (aString copyFrom: 1 to: comma - 1) firstName: (aString copyFrom: comma + 1 to: aString size) ]
]

{ #category : 'printing' }
CBAuthor >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: self name;
		nextPutAll: ')'
]

{ #category : 'private' }
CBAuthor >> setLastName: aLastName firstName: aFirstName [
	"Only the library renames a registered author, so that its registry stays keyed by my name"

	lastName := aLastName trimBoth.
	firstName := aFirstName trimBoth
]
