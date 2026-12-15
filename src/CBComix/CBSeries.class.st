"
I represent a series of albums. I hold only the albums that are owned, and I know which numbers are missing (`missingNumbers`, `missingRanges`). A one-shot is a series with a single album.

My tags (symbols) classify all my albums; the library builds one projection per tag.

## Examples

```
CBSeries exampleMissingRanges
```

## Design Rationale

- Missing numbers are computed from the owned numbered albums, from 1 to the highest owned number: I do not know how many albums the series has in print. `isComplete` is a separate flag set by the user (the serieComplete attribute of the XML).
- Unnumbered albums (number 0) are ignored when computing the gaps.

## Usage

1. `CBLibrary>>seriesNamed:` creates me the first time a name is used and answers the same instance afterwards: I am shared by all my albums.
2. `CBLibrary>>addAlbum:`, `removeAlbum:` and `update:with:` keep my album list in sync with the owned collection.
3. `CBSeriesPresenter` lists the series and shows my albums with my missing ranges.

I am never removed from the library, even when my last album is.
"
Class {
	#name : 'CBSeries',
	#superclass : 'Object',
	#instVars : [
		'name',
		'isComplete',
		'tags',
		'albums'
	],
	#category : 'CBComix-Core',
	#package : 'CBComix',
	#tag : 'Core'
}

{ #category : 'examples' }
CBSeries class >> exampleMissingRanges [
	"Inspect the gaps of a series: (2 to: 3) and (5 to: 8)."

	<example>
	^ self instanceAsterix missingRanges inspect
]

{ #category : 'instances' }
CBSeries class >> instanceAsterix [
	"Astérix of the sample library: albums 1, 4 and 9 are owned, so 2-3 and 5-8 are missing."

	<sampleInstance>
	^ CBLibrary instanceSample seriesNamed: 'Astérix'
]

{ #category : 'instance creation' }
CBSeries class >> named: aString [

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'albums' }
CBSeries >> addAlbum: anAlbum [

	(albums includes: anAlbum) ifFalse: [ albums add: anAlbum ].
	^ anAlbum
]

{ #category : 'tags' }
CBSeries >> addTag: aSymbol [

	tags add: aSymbol asSymbol
]

{ #category : 'albums' }
CBSeries >> albums [

	^ albums copy
]

{ #category : 'printing' }
CBSeries >> displayStringOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'tags' }
CBSeries >> hasTag: aSymbol [

	^ tags includes: aSymbol asSymbol
]

{ #category : 'initialization' }
CBSeries >> initialize [

	super initialize.
	name := ''.
	isComplete := false.
	tags := Set new.
	albums := OrderedCollection new
]

{ #category : 'accessing' }
CBSeries >> isComplete [

	^ isComplete
]

{ #category : 'accessing' }
CBSeries >> isComplete: aBoolean [

	isComplete := aBoolean
]

{ #category : 'testing' }
CBSeries >> isOneShot [

	^ albums size = 1
]

{ #category : 'querying' }
CBSeries >> missingNumbers [
	"Answer the numbers from 1 to my highest owned number that I do not own. Unnumbered albums are ignored."

	| owned |
	owned := (albums select: [ :each | each hasNumber ]) collect: [ :each | each number ] as: Set.
	owned ifEmpty: [ ^ #(  ) ].
	^ (1 to: owned max) reject: [ :each | owned includes: each ]
]

{ #category : 'querying' }
CBSeries >> missingRanges [
	"Answer my missing numbers grouped as intervals of consecutive numbers, e.g. (3 to: 3) and (9 to: 11)."

	| ranges |
	ranges := OrderedCollection new.
	self missingNumbers do: [ :each |
			(ranges notEmpty and: [ ranges last last + 1 = each ])
				ifTrue: [ ranges addLast: (ranges removeLast first to: each) ]
				ifFalse: [ ranges addLast: (each to: each) ] ].
	^ ranges asArray
]

{ #category : 'accessing' }
CBSeries >> name [

	^ name
]

{ #category : 'accessing' }
CBSeries >> name: aString [

	name := aString
]

{ #category : 'accessing' }
CBSeries >> nextNumber [
	"Answer the number following the largest number of my albums, 1 when none is numbered"

	^ (self albums select: [ :each | each hasNumber ]) inject: 1 into: [ :next :each | next max: each number + 1 ]
]

{ #category : 'printing' }
CBSeries >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'albums' }
CBSeries >> removeAlbum: anAlbum [

	albums remove: anAlbum ifAbsent: [ ]
]

{ #category : 'tags' }
CBSeries >> removeTag: aSymbol [

	tags remove: aSymbol asSymbol ifAbsent: [ ]
]

{ #category : 'albums' }
CBSeries >> sortedAlbums [

	^ albums asArray sorted: [ :a :b | a number <= b number ]
]

{ #category : 'tags' }
CBSeries >> tags [

	^ tags copy
]
