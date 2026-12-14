"
I am the abstract common protocol of collections of albums: querying (`albumsMatching:`, `albumsOfSeries:`, `albumsWithTag:`, `albumsSortedBy:`), enumerating and deriving projections (`projectionNamed:rule:`).

My subclasses only define where the albums come from (`albums`): `CBBookCollection` stores them, `CBProjection` computes them from another container.

## Examples

```
CBBookCollection instanceSample
CBProjection exampleBelgianAlbums
```

## Design Rationale

- A projection answers the same protocol as the collection it is built on, so a projection can itself be the source of another projection, and the UI can display either without knowing which it has.

## Usage

Who creates containers and who uses them:

1. `CBLibrary>>initialize` creates the owned `CBBookCollection`; `CBLibrary>>addAlbum:` and `removeAlbum:` change it.
2. `CBLibrary>>rebuildProjections` creates one `CBProjection` per tag with `projectionNamed:rule:` on the owned collection.
3. `CBLookupPresenter>>refresh` reads the albums of the owned collection; `CBXMLExporter>>writeOn:` writes them sorted by entry number.

`albums` answers a new collection each time: changing it does not change me.
"
Class {
	#name : 'CBAlbumContainer',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'CBComix-Core',
	#package : 'CBComix',
	#tag : 'Core'
}

{ #category : 'instances' }
CBAlbumContainer class >> instanceSample [
	"Subclasses answer one of their own instances."

	<sampleInstance>
	^ CBBookCollection instanceSample
]

{ #category : 'testing' }
CBAlbumContainer class >> isAbstract [

	^ self == CBAlbumContainer
]

{ #category : 'accessing' }
CBAlbumContainer >> albums [

	^ self subclassResponsibility
]

{ #category : 'querying' }
CBAlbumContainer >> albumsMatching: aString [

	^ self select: [ :each | each matchesQuery: aString ]
]

{ #category : 'querying' }
CBAlbumContainer >> albumsOfSeries: aSeries [

	^ self select: [ :each | each series == aSeries ]
]

{ #category : 'querying' }
CBAlbumContainer >> albumsSortedBy: aBlock [

	^ self albums asArray sorted: aBlock
]

{ #category : 'querying' }
CBAlbumContainer >> albumsWithTag: aSymbol [

	^ self select: [ :each | each hasTag: aSymbol ]
]

{ #category : 'querying' }
CBAlbumContainer >> detect: aBlock ifNone: anotherBlock [

	^ self albums detect: aBlock ifNone: anotherBlock
]

{ #category : 'enumerating' }
CBAlbumContainer >> do: aBlock [

	self albums do: aBlock
]

{ #category : 'testing' }
CBAlbumContainer >> includes: anAlbum [

	^ self albums includes: anAlbum
]

{ #category : 'initialization' }
CBAlbumContainer >> initialize [

	super initialize.
	name := ''
]

{ #category : 'testing' }
CBAlbumContainer >> isEmpty [

	^ self albums isEmpty
]

{ #category : 'accessing' }
CBAlbumContainer >> name [

	^ name
]

{ #category : 'accessing' }
CBAlbumContainer >> name: aString [

	name := aString
]

{ #category : 'printing' }
CBAlbumContainer >> printOn: aStream [

	aStream
		nextPutAll: name;
		nextPutAll: ' (';
		print: self size;
		nextPutAll: ' albums)'
]

{ #category : 'projections' }
CBAlbumContainer >> projectionNamed: aString rule: aBlock [

	^ CBProjection named: aString on: self rule: aBlock
]

{ #category : 'querying' }
CBAlbumContainer >> select: aBlock [

	^ self albums select: aBlock
]

{ #category : 'accessing' }
CBAlbumContainer >> size [

	^ self albums size
]
