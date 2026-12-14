"
I am a named collection that stores albums: the owned collection of a `CBLibrary` is one of me. See `CBAlbumContainer` for the shared protocol and who uses containers.

## Examples

```
CBBookCollection instanceSample
```

## Usage

`add:` ignores an album I already hold, so I never hold an album twice. I keep albums in insertion order; sort them with `albumsSortedBy:`.

Adding an album to me directly does not register it in its series: go through `CBLibrary>>addAlbum:` for the owned collection.
"
Class {
	#name : 'CBBookCollection',
	#superclass : 'CBAlbumContainer',
	#instVars : [
		'albums'
	],
	#category : 'CBComix-Core',
	#package : 'CBComix',
	#tag : 'Core'
}

{ #category : 'instances' }
CBBookCollection class >> instanceSample [
	"A collection holding the owned albums of the sample library."

	<sampleInstance>
	| collection |
	collection := self named: 'owned'.
	CBLibrary instanceSample owned do: [ :each | collection add: each ].
	^ collection
]

{ #category : 'instance creation' }
CBBookCollection class >> named: aString [

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'adding' }
CBBookCollection >> add: anAlbum [

	(albums includes: anAlbum) ifFalse: [ albums add: anAlbum ].
	^ anAlbum
]

{ #category : 'accessing' }
CBBookCollection >> albums [

	^ albums copy
]

{ #category : 'initialization' }
CBBookCollection >> initialize [

	super initialize.
	albums := OrderedCollection new
]

{ #category : 'removing' }
CBBookCollection >> remove: anAlbum [

	albums remove: anAlbum ifAbsent: [ ]
]
