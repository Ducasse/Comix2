"
I represent an album I am looking for: a series name, a number, a title and notes.

## Examples

```
CBWantedAlbum instanceSerpeDOr
```

## Design Rationale

- I am text only: I do not refer to a `CBSeries`, so wanting an album creates no series in the library. `isInSeriesNamed:` compares series names trimmed and lowercase, like the library registries.

## Usage

1. `CBXMLImporter>>importWanted:` creates me from a wanted element and adds me to the `CBWantedList` of the library.
2. `CBLibrary>>acquire:` turns me into a `CBAlbum` of the owned collection and removes me from the wanted list.

The UI does not show or edit wanted albums yet. A number of 0 means unknown.
"
Class {
	#name : 'CBWantedAlbum',
	#superclass : 'Object',
	#instVars : [
		'seriesName',
		'number',
		'title',
		'notes'
	],
	#category : 'CBComix-Core',
	#package : 'CBComix',
	#tag : 'Core'
}

{ #category : 'instances' }
CBWantedAlbum class >> instanceSerpeDOr [

	<sampleInstance>
	^ (self seriesName: 'Astérix' number: 2)
		  title: 'La Serpe d''or';
		  yourself
]

{ #category : 'instance creation' }
CBWantedAlbum class >> seriesName: aString number: anInteger [

	^ self new
		  seriesName: aString;
		  number: anInteger;
		  yourself
]

{ #category : 'testing' }
CBWantedAlbum >> hasNumber [

	^ number > 0
]

{ #category : 'initialization' }
CBWantedAlbum >> initialize [

	super initialize.
	seriesName := ''.
	number := 0.
	title := ''.
	notes := ''
]

{ #category : 'testing' }
CBWantedAlbum >> isInSeriesNamed: aString [

	^ (CBLibrary normalize: seriesName) = (CBLibrary normalize: aString)
]

{ #category : 'accessing' }
CBWantedAlbum >> notes [

	^ notes
]

{ #category : 'accessing' }
CBWantedAlbum >> notes: aString [

	notes := aString
]

{ #category : 'accessing' }
CBWantedAlbum >> number [

	^ number
]

{ #category : 'accessing' }
CBWantedAlbum >> number: anInteger [

	number := anInteger
]

{ #category : 'printing' }
CBWantedAlbum >> printOn: aStream [

	aStream
		nextPutAll: 'wanted: ';
		nextPutAll: seriesName;
		space;
		print: number
]

{ #category : 'accessing' }
CBWantedAlbum >> seriesName [

	^ seriesName
]

{ #category : 'accessing' }
CBWantedAlbum >> seriesName: aString [

	seriesName := aString
]

{ #category : 'accessing' }
CBWantedAlbum >> title [

	^ title
]

{ #category : 'accessing' }
CBWantedAlbum >> title: aString [

	title := aString
]
