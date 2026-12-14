"
I represent the publisher of albums (the editor attribute of the XML format). I am only a name, shared by all the albums of this publisher.

A publisher with an empty name stands for an unknown publisher (`isUnknown`).

## Examples

```
CBPublisher instanceDargaud
CBPublisher instanceUnknown
```

## Usage

`CBLibrary>>publisherNamed:` creates me the first time a name is used and answers the same instance afterwards; `CBLibrary>>unknownPublisher` answers the shared unknown publisher. `CBXMLImporter>>importAlbum:` and `CBAlbumEditorPresenter>>applyTo:` get publishers this way.

## Implementation Notes

- `CBAlbum>>initialize` sets a fresh unregistered unknown publisher, so that an album always has one; albums of a library get the registered one.
"
Class {
	#name : 'CBPublisher',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'CBComix-Core',
	#package : 'CBComix',
	#tag : 'Core'
}

{ #category : 'instances' }
CBPublisher class >> instanceDargaud [

	<sampleInstance>
	^ self named: 'Dargaud'
]

{ #category : 'instances' }
CBPublisher class >> instanceUnknown [
	"The publisher of an album whose publisher is not known."

	<sampleInstance>
	^ self new
]

{ #category : 'instance creation' }
CBPublisher class >> named: aString [

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'initialization' }
CBPublisher >> initialize [

	super initialize.
	name := ''
]

{ #category : 'testing' }
CBPublisher >> isUnknown [

	^ name isEmpty
]

{ #category : 'accessing' }
CBPublisher >> name [

	^ name
]

{ #category : 'accessing' }
CBPublisher >> name: aString [

	name := aString
]

{ #category : 'printing' }
CBPublisher >> printOn: aStream [

	aStream nextPutAll: (self isUnknown
			 ifTrue: [ '<unknown publisher>' ]
			 ifFalse: [ name ])
]
