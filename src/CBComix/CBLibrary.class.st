"
I am the root of the comic book model: one person's library of albums.

I own the registries of the shared objects (`CBSeries`, `CBAuthor`, `CBPublisher`), the owned collection (a `CBBookCollection` named 'owned'), the wanted list (a `CBWantedList`) and one `CBProjection` per series tag. The key messages are `seriesNamed:`, `authorNamed:` and `publisherNamed:`, which find or create a shared object, and `addAlbum:` / `removeAlbum:` / `update:with:`, which change the owned collection.

## Examples

```
CBLibrary exampleSample
```

## Design Rationale

- Series, authors and publishers are shared through registries keyed by a normalized name (`CBLibrary class>>normalize:`: trimmed, lowercase), so that two albums of the same series point to the very same `CBSeries`. Accents are kept in the key on purpose: 'Asterix' and 'Astérix' are different registry entries; accent folding (`searchNormalize:`) is used for searching only.
- Authors are identified by last and first name (`CBAuthor`). `renameAuthor:lastName:firstName:` fixes a name in all the albums of an author, merging it into the author that already has that name (`mergeAuthor:into:`); `removeAuthor:` removes an author from its albums and forgets it; `suspectedDuplicateAuthors` finds the authors that are probably the same person, for `CBAuthorsPresenter`.
- `removeSeries:` removes a series with all its owned albums; the wanted list keeps its entries.
- The wanted list shares nothing with the owned collection: a wanted album is plain text until `acquire:` turns it into a `CBAlbum` registered in the owned collection.
- Projections are derived data: `rebuildProjections` recomputes one per tag from the owned collection, and STON persistence skips them (`stonAllInstVarNames`).

## Usage

1. `CBLibrary class>>reset` (run by the class initialization) creates the library living in the image, answered by `CBLibrary current`. `CBComixApplication>>initialize` uses it by default.
2. `CBLibrary class>>fromXMLFile:` creates a library filled by a `CBXMLImporter`. `CBLibraryArchive>>loadLatest` uses it to read the latest version of a library folder, and `CBComixApplication>>loadLibrary` and `importXMLFile:` make the library read the current one. `CBLibrary class>>fromSTONFile:` reads one saved with `exportSTONTo:`.
3. The UI changes the library only through `CBComixApplication` (`createAlbumFrom:`, `saveAlbum:from:`, `removeAlbum:`), which then saves the library in its folder and announces `CBLibraryChanged`. Changes sent from a script are neither saved nor announced.

Instances are mutable and not meant to be shared between processes. Series, authors and publishers are never removed from the registries, even when no album refers to them anymore.

## Invariants and Assumptions

- Every album of the owned collection is also in the album list of its series. `addAlbum:`, `removeAlbum:` and `update:with:` keep this true; changing the series of an album directly (`anAlbum series: aSeries`) breaks it.
- Entry numbers grow: `nextEntryNumber` answers one more than the highest entry number owned.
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
	#classVars : [
		'AccentFoldings'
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
	"Answer the letters folded when searching, built once"

	^ AccentFoldings ifNil: [ AccentFoldings := self newAccentFoldings ]
]

{ #category : 'normalizing' }
CBLibrary class >> authorKeyOf: aString [
	"Answer the registry key of the author named aString, written 'Last, First' or 'Last'"

	^ self normalize: (CBAuthor named: aString) name
]

{ #category : 'normalizing' }
CBLibrary class >> commonPrefixSizeOf: aString and: otherString [

	| size |
	size := 0.
	[ size < aString size and: [ (aString at: size + 1) = (otherString at: size + 1) ] ] whileTrue: [ size := size + 1 ].
	^ size
]

{ #category : 'accessing' }
CBLibrary class >> current [

	^ current
]

{ #category : 'accessing' }
CBLibrary class >> current: aLibrary [

	current := aLibrary
]

{ #category : 'examples' }
CBLibrary class >> exampleSample [
	"Inspect the sample library: its owned collection, wanted list and one projection per tag."

	<example>
	^ self instanceSample inspect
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

{ #category : 'instances' }
CBLibrary class >> instanceSample [
	"A small library: Astérix 1, 4 and 9, Gaston 1, and Astérix 2 on the wanted list."

	<sampleInstance>
	| library |
	library := self new.
	(library seriesNamed: 'Astérix')
		addTag: #humour;
		addTag: #french.
	(library seriesNamed: 'Gaston')
		addTag: #humour;
		addTag: #belgian.
	#( #( 'Astérix' 1 'Astérix le Gaulois' 1961 #( 'Goscinny' 'Uderzo' ) )
	   #( 'Astérix' 4 'Astérix gladiateur' 1964 #( 'Goscinny' 'Uderzo' ) )
	   #( 'Astérix' 9 'Astérix et les Normands' 1966 #( 'Goscinny' 'Uderzo' ) )
	   #( 'Gaston' 1 'Gare aux gaffes' 0 #( 'Franquin' ) ) ) do: [ :each |
			library addAlbum: (CBAlbum new
					 series: (library seriesNamed: each first);
					 number: each second;
					 title: each third;
					 year: each fourth;
					 publisher: (library publisherNamed: 'Dargaud');
					 authors: (each fifth collect: [ :authorName | library authorNamed: authorName ]);
					 entryNumber: library nextEntryNumber;
					 yourself) ].
	library addWanted: ((CBWantedAlbum seriesName: 'Astérix' number: 2)
			 title: 'La Serpe d''or';
			 yourself).
	library rebuildProjections.
	^ library
]

{ #category : 'normalizing' }
CBLibrary class >> is: aString oneEditFrom: otherString [
	"Answer whether aString and otherString differ by exactly one inserted, deleted or replaced character"

	| short long prefix |
	aString size <= otherString size
		ifTrue: [
				short := aString.
				long := otherString ]
		ifFalse: [
				short := otherString.
				long := aString ].
	long size - short size > 1 ifTrue: [ ^ false ].
	prefix := self commonPrefixSizeOf: short and: long.
	prefix = long size ifTrue: [ ^ false ].
	^ short size = long size
		  ifTrue: [ (short allButFirst: prefix + 1) = (long allButFirst: prefix + 1) ]
		  ifFalse: [ (short allButFirst: prefix) = (long allButFirst: prefix + 1) ]
]

{ #category : 'normalization' }
CBLibrary class >> newAccentFoldings [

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

{ #category : 'authors' }
CBLibrary >> albumsOfAuthor: anAuthor [

	^ owned select: [ :each | each authors includes: anAuthor ]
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

{ #category : 'private' }
CBLibrary >> areKeys: someKeys similarTo: otherKeys [
	"Answer whether two authors are probably the same person: same name but for case and accents; compatible first names (equal or one missing) and last names equal or one letter apart; or the same last name and first names one letter apart.
	The keys are answered by `searchKeysOf:`"

	| last otherLast first otherFirst |
	(someKeys at: 1) = (otherKeys at: 1) ifTrue: [ ^ true ].
	last := someKeys at: 2.
	otherLast := otherKeys at: 2.
	first := someKeys at: 3.
	otherFirst := otherKeys at: 3.
	((first = otherFirst or: [ first isEmpty or: [ otherFirst isEmpty ] ]) and: [
		 last = otherLast or: [ self isName: last oneLetterFrom: otherLast ] ]) ifTrue: [ ^ true ].
	^ last = otherLast and: [ self isName: first oneLetterFrom: otherFirst ]
]

{ #category : 'authors' }
CBLibrary >> authorAlbumCounts [
	"Answer, for each author of an album, how many albums it has, in one pass over the albums"

	| counts |
	counts := IdentityDictionary new.
	owned do: [ :album | album authors do: [ :each | counts at: each put: (counts at: each ifAbsent: [ 0 ]) + 1 ] ].
	^ counts
]

{ #category : 'registries' }
CBLibrary >> authorLastName: aLastName firstName: aFirstName [

	^ self authorNamed: (CBAuthor nameOfLastName: aLastName firstName: aFirstName)
]

{ #category : 'registries' }
CBLibrary >> authorNamed: aString [
	"Answer the author named aString ('Last, First' or 'Last'), registering it the first time"

	^ authors at: (self class authorKeyOf: aString) ifAbsentPut: [ CBAuthor named: aString ]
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

{ #category : 'private' }
CBLibrary >> groupsOfSimilarAuthors [
	"Answer the authors grouped by similarity: two similar authors are in the same group, also through other authors.
	The names are normalized once per author, not once per pair: there are about n²/2 pairs"

	| all keys groupOf |
	all := self allAuthors asArray.
	keys := all collect: [ :each | self searchKeysOf: each ].
	groupOf := IdentityDictionary new.
	all do: [ :each | groupOf at: each put: (OrderedCollection with: each) ].
	1 to: all size do: [ :i |
			i + 1 to: all size do: [ :j |
					((groupOf at: (all at: i)) ~~ (groupOf at: (all at: j)) and: [ self areKeys: (keys at: i) similarTo: (keys at: j) ]) ifTrue: [
						self join: (groupOf at: (all at: j)) into: (groupOf at: (all at: i)) in: groupOf ] ] ].
	^ groupOf values asIdentitySet asArray
]

{ #category : 'registries' }
CBLibrary >> hasAuthorNamed: aString [

	^ authors includesKey: (self class authorKeyOf: aString)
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

{ #category : 'private' }
CBLibrary >> isName: aString oneLetterFrom: otherString [
	"Answer whether aString and otherString, of at least 5 letters, are one letter apart"

	((aString size - otherString size) abs > 1 or: [ (aString size min: otherString size) < 5 ]) ifTrue: [ ^ false ].
	^ self class is: aString oneEditFrom: otherString
]

{ #category : 'private' }
CBLibrary >> join: aGroup into: otherGroup in: aGroupDictionary [

	aGroup do: [ :each |
			otherGroup add: each.
			aGroupDictionary at: each put: otherGroup ]
]

{ #category : 'authors' }
CBLibrary >> mergeAuthor: anAuthor into: otherAuthor [
	"Replace anAuthor by otherAuthor in all the albums, then forget anAuthor, which remembers otherAuthor for those still holding it"

	anAuthor == otherAuthor ifTrue: [ ^ otherAuthor ].
	owned do: [ :each | each replaceAuthor: anAuthor with: otherAuthor ].
	self unregisterAuthor: anAuthor.
	anAuthor mergedInto: otherAuthor.
	^ otherAuthor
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

{ #category : 'authors' }
CBLibrary >> removeAuthor: anAuthor [
	"Remove anAuthor from all its albums and forget it"

	(self albumsOfAuthor: anAuthor) do: [ :each | each removeAuthor: anAuthor ].
	self unregisterAuthor: anAuthor
]

{ #category : 'removing' }
CBLibrary >> removeSeries: aSeries [
	"Remove aSeries and all its owned albums"

	aSeries albums copy do: [ :each | self removeAlbum: each ].
	(series at: (self class normalize: aSeries name) ifAbsent: [ nil ]) == aSeries ifTrue: [
		series removeKey: (self class normalize: aSeries name) ]
]

{ #category : 'authors' }
CBLibrary >> removeUnusedAuthors [
	"Forget the authors of no album"

	self unusedAuthors do: [ :each | self unregisterAuthor: each ]
]

{ #category : 'authors' }
CBLibrary >> renameAuthor: anAuthor lastName: aLastName firstName: aFirstName [
	"Give anAuthor these names, fixing all its albums at once. When another author already has them, merge anAuthor into it. Answer the author that remains"

	| key existing |
	key := self class authorKeyOf: (CBAuthor nameOfLastName: aLastName firstName: aFirstName).
	existing := authors at: key ifAbsent: [ nil ].
	(existing isNotNil and: [ existing ~~ anAuthor ]) ifTrue: [
			self mergeAuthor: anAuthor into: existing.
			^ existing ].
	self unregisterAuthor: anAuthor.
	anAuthor setLastName: aLastName firstName: aFirstName.
	authors at: key put: anAuthor.
	^ anAuthor
]

{ #category : 'private' }
CBLibrary >> searchKeysOf: anAuthor [
	"Answer the names of anAuthor as they are compared: full name, last name and first name, without case nor accents"

	^ {
		  (self class searchNormalize: anAuthor name).
		  (self class searchNormalize: anAuthor lastName).
		  (self class searchNormalize: anAuthor firstName) }
]

{ #category : 'registries' }
CBLibrary >> seriesNamed: aString [

	^ series at: (self class normalize: aString) ifAbsentPut: [ CBSeries named: aString trimBoth ]
]

{ #category : 'authors' }
CBLibrary >> suspectedDuplicateAuthors [
	"Answer groups of authors that are probably the same person: same name but for case and accents, same last name with one first name missing, or names one letter apart. Each group is sorted by name"

	^ (self groupsOfSimilarAuthors
		   select: [ :each | each size > 1 ]
		   thenCollect: [ :each | each asArray sorted: [ :author | author name ] ascending ]) asArray sorted:
		  [ :each | each first name ] ascending
]

{ #category : 'registries' }
CBLibrary >> unknownPublisher [

	^ self publisherNamed: ''
]

{ #category : 'private' }
CBLibrary >> unregisterAuthor: anAuthor [

	(authors at: (self class normalize: anAuthor name) ifAbsent: [ nil ]) == anAuthor ifTrue: [
		authors removeKey: (self class normalize: anAuthor name) ]
]

{ #category : 'authors' }
CBLibrary >> unusedAuthors [

	| counts |
	counts := self authorAlbumCounts.
	^ self allAuthors reject: [ :each | counts includesKey: each ]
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
