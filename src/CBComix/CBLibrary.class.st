"
I am the root of the model. I own:
- the registries of series, authors and publishers (unique by normalized name),
- the owned collection (the main one),
- the wanted list (independent from owned),
- the projections, one per tag, rebuilt from owned (they are not saved).

CBLibrary current is the library living in the image.
"
Class {
	#name : 'CBLibrary',
	#superclass : 'Object',
	#instVars : [
		'series',
		'authors',
		'publishers',
		'owned',
		'wanted',
		'projections'
	],
	#classInstVars : [
		'current'
	],
	#category : 'CBComix-Core',
	#package : 'CBComix',
	#tag : 'Core'
}

{ #category : 'normalization' }
CBLibrary class >> accentFoldings [

	^ Dictionary new
		  at: $à put: 'a';
		  at: $â put: 'a';
		  at: $ä put: 'a';
		  at: $á put: 'a';
		  at: $ã put: 'a';
		  at: $å put: 'a';
		  at: $ç put: 'c';
		  at: $é put: 'e';
		  at: $è put: 'e';
		  at: $ê put: 'e';
		  at: $ë put: 'e';
		  at: $í put: 'i';
		  at: $ì put: 'i';
		  at: $î put: 'i';
		  at: $ï put: 'i';
		  at: $ñ put: 'n';
		  at: $ó put: 'o';
		  at: $ò put: 'o';
		  at: $ô put: 'o';
		  at: $ö put: 'o';
		  at: $õ put: 'o';
		  at: $ú put: 'u';
		  at: $ù put: 'u';
		  at: $û put: 'u';
		  at: $ü put: 'u';
		  at: $ý put: 'y';
		  at: $ÿ put: 'y';
		  at: $œ put: 'oe';
		  at: $æ put: 'ae';
		  yourself
]

{ #category : 'accessing' }
CBLibrary class >> current [

	^ current
]

{ #category : 'accessing' }
CBLibrary class >> current: aLibrary [

	current := aLibrary
]

{ #category : 'persistence' }
CBLibrary class >> fromSTONFile: aFileReference [

	^ (aFileReference readStreamDo: [ :stream | STON fromStream: stream ])
		  rebuildProjections;
		  yourself
]

{ #category : 'persistence' }
CBLibrary class >> fromXMLFile: aFileReference [

	| library |
	library := self new.
	(CBXMLImporter on: library) importFile: aFileReference.
	^ library
]

{ #category : 'class initialization' }
CBLibrary class >> initialize [

	self reset
]

{ #category : 'normalizing' }
CBLibrary class >> normalize: aString [

	^ aString trimBoth asLowercase
]

{ #category : 'class initialization' }
CBLibrary class >> reset [

	current := self new
]

{ #category : 'normalization' }
CBLibrary class >> searchNormalize: aString [
	"Like normalize: but also folds accents, so that 'asterix' matches 'Astérix'. Used for searching only, never for registry identity."

	| foldings |
	foldings := self accentFoldings.
	^ String streamContents: [ :stream |
		  (self normalize: aString) do: [ :each | stream nextPutAll: (foldings at: each ifAbsent: [ each asString ]) ] ]
]

{ #category : 'persistence' }
CBLibrary class >> stonAllInstVarNames [

	^ super stonAllInstVarNames copyWithout: #projections
]

{ #category : 'buying' }
CBLibrary >> acquire: aWantedAlbum [

	| album |
	album := CBAlbum new
		         title: aWantedAlbum title;
		         number: aWantedAlbum number;
		         notes: aWantedAlbum notes;
		         series: (self seriesNamed: aWantedAlbum seriesName);
		         publisher: self unknownPublisher;
		         entryNumber: self nextEntryNumber;
		         entryDate: Date today;
		         yourself.
	self addAlbum: album.
	wanted remove: aWantedAlbum.
	^ album
]

{ #category : 'owned' }
CBLibrary >> addAlbum: anAlbum [

	owned add: anAlbum.
	anAlbum series addAlbum: anAlbum.
	^ anAlbum
]

{ #category : 'projections' }
CBLibrary >> addProjection: aProjection [

	projections at: aProjection name asSymbol put: aProjection.
	^ aProjection
]

{ #category : 'wanted' }
CBLibrary >> addWanted: aWantedAlbum [

	^ wanted add: aWantedAlbum
]

{ #category : 'registries' }
CBLibrary >> allAuthors [

	^ authors values
]

{ #category : 'registries' }
CBLibrary >> allPublishers [

	^ publishers values
]

{ #category : 'registries' }
CBLibrary >> allSeries [

	^ series values
]

{ #category : 'tags' }
CBLibrary >> allTags [

	^ series values inject: Set new into: [ :result :each |
			  result addAll: each tags.
			  result ]
]

{ #category : 'registries' }
CBLibrary >> authorNamed: aString [

	^ authors at: (self class normalize: aString) ifAbsentPut: [ CBAuthor named: aString trimBoth ]
]

{ #category : 'persistence' }
CBLibrary >> exportSTONTo: aFileReference [

	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :stream | STON put: self onStreamPretty: stream ]
]

{ #category : 'persistence' }
CBLibrary >> exportXMLTo: aFileReference [

	(CBXMLExporter on: self) writeTo: aFileReference
]

{ #category : 'registries' }
CBLibrary >> hasAuthorNamed: aString [

	^ authors includesKey: (self class normalize: aString)
]

{ #category : 'registries' }
CBLibrary >> hasPublisherNamed: aString [

	^ publishers includesKey: (self class normalize: aString)
]

{ #category : 'registries' }
CBLibrary >> hasSeriesNamed: aString [

	^ series includesKey: (self class normalize: aString)
]

{ #category : 'initialization' }
CBLibrary >> initialize [

	super initialize.
	series := Dictionary new.
	authors := Dictionary new.
	publishers := Dictionary new.
	owned := CBBookCollection named: 'owned'.
	wanted := CBWantedList new.
	projections := Dictionary new
]

{ #category : 'owned' }
CBLibrary >> nextEntryNumber [

	^ (owned albums inject: 0 into: [ :max :each | max max: each entryNumber ]) + 1
]

{ #category : 'accessing' }
CBLibrary >> owned [

	^ owned
]

{ #category : 'owned' }
CBLibrary >> owns: anAlbum [

	^ owned includes: anAlbum
]

{ #category : 'projections' }
CBLibrary >> projectionNamed: aString [

	^ projections at: aString asSymbol
]

{ #category : 'projections' }
CBLibrary >> projections [

	^ projections copy
]

{ #category : 'registries' }
CBLibrary >> publisherNamed: aString [

	^ publishers at: (self class normalize: aString) ifAbsentPut: [ CBPublisher named: aString trimBoth ]
]

{ #category : 'projections' }
CBLibrary >> rebuildProjections [

	projections := Dictionary new.
	self allTags do: [ :tag | self addProjection: (owned projectionNamed: tag asString rule: [ :album | album hasTag: tag ]) ]
]

{ #category : 'owned' }
CBLibrary >> removeAlbum: anAlbum [

	owned remove: anAlbum.
	anAlbum series removeAlbum: anAlbum
]

{ #category : 'registries' }
CBLibrary >> seriesNamed: aString [

	^ series at: (self class normalize: aString) ifAbsentPut: [ CBSeries named: aString trimBoth ]
]

{ #category : 'registries' }
CBLibrary >> unknownPublisher [

	^ self publisherNamed: ''
]

{ #category : 'albums' }
CBLibrary >> update: anAlbum with: aBlock [
	"Apply aBlock to anAlbum, keeping series album lists consistent if aBlock changes the series."

	| oldSeries |
	oldSeries := anAlbum series.
	aBlock value: anAlbum.
	oldSeries == anAlbum series ifFalse: [
			oldSeries removeAlbum: anAlbum.
			anAlbum series addAlbum: anAlbum ].
	^ anAlbum
]

{ #category : 'accessing' }
CBLibrary >> wanted [

	^ wanted
]
