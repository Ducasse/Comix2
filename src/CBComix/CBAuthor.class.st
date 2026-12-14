"
I represent an author of albums. I am only a name, shared by all the albums of this author.

## Examples

```
CBAuthor instanceGoscinny
```

## Usage

`CBLibrary>>authorNamed:` creates me the first time a name is used and answers the same instance afterwards (names are compared trimmed and lowercase). `CBXMLImporter>>importAlbum:` and `CBAlbumEditorPresenter>>applyTo:` get authors this way.

## Invariants and Assumptions

- Changing my name does not update the registry key of the library: rename an author by creating a new one.
"
Class {
	#name : 'CBAuthor',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'CBComix-Core',
	#package : 'CBComix',
	#tag : 'Core'
}

{ #category : 'instances' }
CBAuthor class >> instanceGoscinny [

	<sampleInstance>
	^ self named: 'Goscinny'
]

{ #category : 'instance creation' }
CBAuthor class >> named: aString [

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'printing' }
CBAuthor >> displayStringOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'initialization' }
CBAuthor >> initialize [

	super initialize.
	name := ''
]

{ #category : 'accessing' }
CBAuthor >> name [

	^ name
]

{ #category : 'accessing' }
CBAuthor >> name: aString [

	name := aString
]

{ #category : 'printing' }
CBAuthor >> printOn: aStream [

	super printOn: aStream. 
	aStream 
		nextPutAll: ' (';
		nextPutAll: name;
		nextPutAll: ')'
]
