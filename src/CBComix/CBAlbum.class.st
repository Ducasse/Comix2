"
I represent an album that is owned: title, number in its series, year, original edition or not, notes, and the entry number and date it was registered with.

I point to shared objects of the library: my `CBSeries`, my `CBPublisher` and my `CBAuthor`s. My tags are those of my series. `matchesQuery:` tells whether every word of a query appears in my title, series name or author names, ignoring case and accents.

## Examples

```
CBAlbum instanceAsterixLeGaulois
```

## Design Rationale

- Tags belong to the series, not to the album: all albums of a series are classified the same way, and tagging a series once retags all its albums.
- A number or a year of 0 means unknown (`hasNumber`, `hasYear`), rather than nil, so that sorting and printing need no nil checks.

## Usage

1. Albums are created by `CBXMLImporter>>importAlbum:` when a file is imported, by `CBComixApplication>>createAlbumFrom:` when the album editor saves a new album, and by `CBLibrary>>acquire:` when a wanted album is bought.
2. `CBLibrary>>addAlbum:` registers me in the owned collection and in my series; `CBLibrary>>removeAlbum:` removes me from both.
3. `CBAlbumEditorPresenter>>applyTo:` changes my values, inside `CBLibrary>>update:with:` so that my series stays consistent.

`CBAlbumEditorPresenter` and `CBSeriesLine` also create albums that are never added to a library: the blank album of entry mode and the placeholder album of a missing range.

Instances are mutable.

## Invariants and Assumptions

- My series is set before I am printed, displayed or searched: a fresh `CBAlbum new` has no series.
"
Class {
	#name : 'CBAlbum',
	#superclass : 'Object',
	#instVars : [
		'title',
		'number',
		'year',
		'isOriginal',
		'notes',
		'entryNumber',
		'entryDate',
		'series',
		'publisher',
		'authors'
	],
	#category : 'CBComix-Core',
	#package : 'CBComix',
	#tag : 'Core'
}

{ #category : 'instances' }
CBAlbum class >> instanceAsterixLeGaulois [
	"Astérix 1, taken from the sample library so that its series, publisher and authors are the shared ones."

	<sampleInstance>
	^ CBLibrary instanceSample owned detect: [ :each | each title = 'Astérix le Gaulois' ] ifNone: [ self new ]
]

{ #category : 'authors' }
CBAlbum >> addAuthor: anAuthor [

	(authors includes: anAuthor) ifFalse: [ authors add: anAuthor ].
	^ anAuthor
]

{ #category : 'authors' }
CBAlbum >> authors [

	^ authors copy
]

{ #category : 'accessing' }
CBAlbum >> authors: aCollection [

	authors := aCollection asOrderedCollection
]

{ #category : 'printing' }
CBAlbum >> displayStringOn: aStream [

	aStream
		displayPrint: series;
		space;
		displayPrint: number;
		nextPutAll: ' - ';
		nextPutAll: title
]

{ #category : 'accessing' }
CBAlbum >> entryDate [

	^ entryDate
]

{ #category : 'accessing' }
CBAlbum >> entryDate: aDate [

	entryDate := aDate
]

{ #category : 'accessing' }
CBAlbum >> entryNumber [

	^ entryNumber
]

{ #category : 'accessing' }
CBAlbum >> entryNumber: anInteger [

	entryNumber := anInteger
]

{ #category : 'testing' }
CBAlbum >> hasNumber [

	^ number > 0
]

{ #category : 'tags' }
CBAlbum >> hasTag: aSymbol [

	^ series hasTag: aSymbol
]

{ #category : 'testing' }
CBAlbum >> hasYear [

	^ year > 0
]

{ #category : 'initialization' }
CBAlbum >> initialize [

	super initialize.
	title := ''.
	number := 0.
	year := 0.
	isOriginal := true.
	notes := ''.
	entryNumber := 0.
	entryDate := Date today.
	publisher := CBPublisher new.
	authors := OrderedCollection new
]

{ #category : 'accessing' }
CBAlbum >> isOriginal [

	^ isOriginal
]

{ #category : 'accessing' }
CBAlbum >> isOriginal: aBoolean [

	isOriginal := aBoolean
]

{ #category : 'searching' }
CBAlbum >> matchesQuery: aString [
	"Every word of aString must appear in my search text, ignoring case and accents."

	| text |
	text := CBLibrary searchNormalize: self searchText.
	^ (CBLibrary searchNormalize: aString) substrings allSatisfy: [ :each | text includesSubstring: each ]
]

{ #category : 'accessing' }
CBAlbum >> notes [

	^ notes
]

{ #category : 'accessing' }
CBAlbum >> notes: aString [

	notes := aString
]

{ #category : 'accessing' }
CBAlbum >> number [

	^ number
]

{ #category : 'accessing' }
CBAlbum >> number: anInteger [

	number := anInteger
]

{ #category : 'printing' }
CBAlbum >> printOn: aStream [

	super printOn: aStream. 
	aStream
		nextPutAll: ' (';
		print: series;
		space;
		print: number;
		nextPutAll: ' - ';
		nextPutAll: title;
		nextPutAll: ')'
]

{ #category : 'accessing' }
CBAlbum >> publisher [

	^ publisher
]

{ #category : 'accessing' }
CBAlbum >> publisher: aPublisher [

	publisher := aPublisher
]

{ #category : 'authors' }
CBAlbum >> removeAuthor: anAuthor [

	authors remove: anAuthor ifAbsent: [ ]
]

{ #category : 'authors' }
CBAlbum >> replaceAuthor: anAuthor with: otherAuthor [
	"Put otherAuthor at the place of anAuthor in my authors; when I already have otherAuthor, just drop anAuthor"

	| index |
	index := authors indexOf: anAuthor.
	index = 0 ifTrue: [ ^ self ].
	(authors includes: otherAuthor)
		ifTrue: [ authors removeIndex: index ]
		ifFalse: [ authors at: index put: otherAuthor ]
]

{ #category : 'searching' }
CBAlbum >> searchText [
	"Answer the text a query is matched against: title, series name and author names."

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: title;
				  space;
				  nextPutAll: series name.
			  authors do: [ :each |
					  stream
						  space;
						  nextPutAll: each name ] ]
]

{ #category : 'accessing' }
CBAlbum >> series [

	^ series
]

{ #category : 'accessing' }
CBAlbum >> series: aSeries [

	series := aSeries
]

{ #category : 'tags' }
CBAlbum >> tags [

	^ series tags
]

{ #category : 'accessing' }
CBAlbum >> title [

	^ title
]

{ #category : 'accessing' }
CBAlbum >> title: aString [

	title := aString
]

{ #category : 'accessing' }
CBAlbum >> year [

	^ year
]

{ #category : 'accessing' }
CBAlbum >> year: anInteger [

	year := anInteger
]
