"
I am one line of the album list of `CBSeriesPresenter`: either an owned album, or a placeholder (a range of missing numbers, or the heading of the unnumbered albums).

I give the text to show (`label`) and tell whether I am a placeholder (`isPlaceholder`), shown greyed and without action. `withAlbumDo:` gives my album only when I have a real one.

## Examples

```
CBSeriesLine exampleLinesOfAsterix
```

## Design Rationale

- Placeholders hold a fresh `CBAlbum` that belongs to no library, so I never hold nil. Clients must go through `withAlbumDo:` to reach a real album.

## Usage

`CBSeriesPresenter class>>linesFor:` creates the lines of a series with `album:`, `missing:` and `heading:`; `CBSeriesPresenter class>>summaryFor:` uses `rangeText:`. Lines are immutable and rebuilt at each refresh.
"
Class {
	#name : 'CBSeriesLine',
	#superclass : 'Object',
	#instVars : [
		'label',
		'album',
		'isPlaceholder'
	],
	#category : 'CBComix-UI-Presenters',
	#package : 'CBComix-UI',
	#tag : 'Presenters'
}

{ #category : 'instance creation' }
CBSeriesLine class >> album: anAlbum [

	^ self new
		  setLabel: (anAlbum hasNumber
				   ifTrue: [ anAlbum number printString , ' - ' , anAlbum title ]
				   ifFalse: [ anAlbum title ])
		  album: anAlbum
		  placeholder: false
]

{ #category : 'examples' }
CBSeriesLine class >> exampleLinesOfAsterix [
	"Inspect the lines shown for Astérix: owned albums interleaved with missing ranges."

	<example>
	^ (CBSeriesPresenter linesFor: CBSeries instanceAsterix) inspect
]

{ #category : 'instance creation' }
CBSeriesLine class >> heading: aString [

	^ self new setLabel: '— ' , aString , ' —' album: CBAlbum new placeholder: true
]

{ #category : 'instances' }
CBSeriesLine class >> instanceAlbum [

	<sampleInstance>
	^ self album: CBAlbum instanceAsterixLeGaulois
]

{ #category : 'instances' }
CBSeriesLine class >> instanceMissing [

	<sampleInstance>
	^ self missing: (5 to: 8)
]

{ #category : 'instance creation' }
CBSeriesLine class >> missing: anInterval [

	^ self new setLabel: '— ' , (self rangeText: anInterval) , ' missing —' album: CBAlbum new placeholder: true
]

{ #category : 'printing' }
CBSeriesLine class >> rangeText: anInterval [
	"Answer '7' for (7 to: 7) and '9–11' for (9 to: 11)."

	^ anInterval first = anInterval last
		  ifTrue: [ anInterval first printString ]
		  ifFalse: [ anInterval first printString , '–' , anInterval last printString ]
]

{ #category : 'testing' }
CBSeriesLine >> hasAlbum: anAlbum [
	"Answer whether I show anAlbum. A placeholder shows no album"

	^ isPlaceholder not and: [ album == anAlbum ]
]

{ #category : 'testing' }
CBSeriesLine >> isPlaceholder [

	^ isPlaceholder
]

{ #category : 'accessing' }
CBSeriesLine >> label [

	^ label
]

{ #category : 'printing' }
CBSeriesLine >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: label;
		nextPutAll: ')'
]

{ #category : 'initialization' }
CBSeriesLine >> setLabel: aString album: anAlbum placeholder: aBoolean [

	label := aString.
	album := anAlbum.
	isPlaceholder := aBoolean
]

{ #category : 'accessing' }
CBSeriesLine >> withAlbumDo: aBlock [
	"Evaluate aBlock with my album, unless I am a placeholder."

	isPlaceholder ifFalse: [ aBlock value: album ]
]
