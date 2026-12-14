"
I hold the albums looked for (`CBWantedAlbum`). I share nothing with the owned collection.

## Examples

```
CBWantedList instanceSample
```

## Usage

`CBLibrary>>initialize` creates me; `CBLibrary>>addWanted:` and `CBLibrary>>acquire:` change me; `CBXMLExporter>>writeOn:` writes my entries. `add:` ignores an entry I already hold, and `entries` answers a copy.
"
Class {
	#name : 'CBWantedList',
	#superclass : 'Object',
	#instVars : [
		'entries'
	],
	#category : 'CBComix-Core',
	#package : 'CBComix',
	#tag : 'Core'
}

{ #category : 'instances' }
CBWantedList class >> instanceSample [

	<sampleInstance>
	^ self new
		  add: CBWantedAlbum instanceSerpeDOr;
		  add: (CBWantedAlbum seriesName: 'Gaston' number: 2);
		  yourself
]

{ #category : 'adding' }
CBWantedList >> add: aWantedAlbum [

	(entries includes: aWantedAlbum) ifFalse: [ entries add: aWantedAlbum ].
	^ aWantedAlbum
]

{ #category : 'enumerating' }
CBWantedList >> do: aBlock [

	entries do: aBlock
]

{ #category : 'accessing' }
CBWantedList >> entries [

	^ entries copy
]

{ #category : 'querying' }
CBWantedList >> entriesForSeriesNamed: aString [

	^ entries select: [ :each | each isInSeriesNamed: aString ]
]

{ #category : 'testing' }
CBWantedList >> includes: aWantedAlbum [

	^ entries includes: aWantedAlbum
]

{ #category : 'initialization' }
CBWantedList >> initialize [

	super initialize.
	entries := OrderedCollection new
]

{ #category : 'testing' }
CBWantedList >> isEmpty [

	^ entries isEmpty
]

{ #category : 'removing' }
CBWantedList >> remove: aWantedAlbum [

	entries remove: aWantedAlbum ifAbsent: [ ]
]

{ #category : 'accessing' }
CBWantedList >> size [

	^ entries size
]
