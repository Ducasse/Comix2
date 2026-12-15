"
I test `CBLibrary`: registries unique by normalized name, keeping series album lists in sync, entry numbers, acquiring wanted albums, projections, normalization, and the STON and XML round trips.
The round trips write to a memory file system. `testCurrent` only reads `CBLibrary current` and does not change it.
"
Class {
	#name : 'CBLibraryTest',
	#superclass : 'TestCase',
	#instVars : [
		'library'
	],
	#category : 'CBComix-Tests-Core',
	#package : 'CBComix-Tests',
	#tag : 'Core'
}

{ #category : 'helpers' }
CBLibraryTest >> albumNumber: anInteger by: authorNames [

	^ library addAlbum: (CBAlbum new
			   series: (library seriesNamed: 'Astérix');
			   number: anInteger;
			   authors: (authorNames collect: [ :each | library authorNamed: each ]);
			   yourself)
]

{ #category : 'running' }
CBLibraryTest >> setUp [

	super setUp.
	library := CBLibrary new
]

{ #category : 'tests' }
CBLibraryTest >> testAcquire [

	| wanted album |
	library addAlbum: (CBAlbum new
			 series: (library seriesNamed: 'Gaston');
			 number: 9;
			 entryNumber: 41;
			 yourself).
	wanted := library addWanted: ((CBWantedAlbum seriesName: 'gaston' number: 10)
			           title: 'Le cas Lagaffe';
			           notes: 'first edition';
			           yourself).
	album := library acquire: wanted.
	self assert: library wanted isEmpty.
	self assert: (library owns: album).
	self assert: album series identicalTo: (library seriesNamed: 'Gaston').
	self assert: (album series albums includes: album).
	self assert: album number equals: 10.
	self assert: album title equals: 'Le cas Lagaffe'.
	self assert: album notes equals: 'first edition'.
	self assert: album publisher isUnknown.
	self assert: album entryNumber equals: 42
]

{ #category : 'tests' }
CBLibraryTest >> testAddAlbumRegistersInSeries [

	| album |
	album := library addAlbum: (CBAlbum new
			          series: (library seriesNamed: 'Gaston');
			          yourself).
	self assert: (library owns: album).
	self assert: ((library seriesNamed: 'Gaston') albums includes: album)
]

{ #category : 'tests' }
CBLibraryTest >> testAddProjection [

	| projection |
	projection := library addProjection: (library owned projectionNamed: 'recent' rule: [ :each | each year > 2020 ]).
	self
		assert: (library projectionNamed: 'recent') 
		identicalTo: projection
]

{ #category : 'tests - authors' }
CBLibraryTest >> testAlbumsOfAuthor [

	| one two |
	one := self albumNumber: 1 by: #( 'Goscinny, René' 'Uderzo, Albert' ).
	two := self albumNumber: 2 by: #( 'Goscinny, René' ).
	self albumNumber: 3 by: #( 'Uderzo, Albert' ).
	self assertCollection: (library albumsOfAuthor: (library authorNamed: 'Goscinny, René')) hasSameElements: {
			one.
			two }
]

{ #category : 'tests' }
CBLibraryTest >> testAllTags [

	(library seriesNamed: 'Gaston') addTag: #belgian.
	(library seriesNamed: 'Spirou')
		addTag: #belgian;
		addTag: #humor.
	self assert: library allTags equals: #( #belgian #humor ) asSet
]

{ #category : 'tests - authors' }
CBLibraryTest >> testAuthorLastNameFirstNameIsTheRegisteredAuthor [

	self assert: (library authorLastName: ' Goscinny ' firstName: 'René') identicalTo: (library authorNamed: 'goscinny, rené')
]

{ #category : 'tests' }
CBLibraryTest >> testCurrent [

	self assert: (CBLibrary current isMemberOf: CBLibrary)
]

{ #category : 'tests - authors' }
CBLibraryTest >> testDifferentFirstNamesAreDifferentAuthors [

	self deny: (library authorNamed: 'Goscinny, René') identicalTo: (library authorNamed: 'Goscinny, Anne').
	self deny: (library authorNamed: 'Goscinny, René') identicalTo: (library authorNamed: 'Goscinny')
]

{ #category : 'tests' }
CBLibraryTest >> testHasAuthorAndPublisherNamed [

	self deny: (library hasAuthorNamed: 'Franquin').
	self deny: (library hasPublisherNamed: 'Dupuis').
	library authorNamed: 'Franquin'.
	library publisherNamed: 'Dupuis'.
	self assert: (library hasAuthorNamed: ' franquin').
	self assert: (library hasPublisherNamed: 'DUPUIS')
]

{ #category : 'tests' }
CBLibraryTest >> testHasSeriesNamed [

	self deny: (library hasSeriesNamed: 'Gaston').
	library seriesNamed: 'Gaston'.
	self assert: (library hasSeriesNamed: 'GASTON')
]

{ #category : 'tests - authors' }
CBLibraryTest >> testIsOneEditFrom [

	self assert: (CBLibrary is: 'gosciny' oneEditFrom: 'goscinny').
	self assert: (CBLibrary is: 'goscinny' oneEditFrom: 'gosciny').
	self assert: (CBLibrary is: 'franquin' oneEditFrom: 'franquyn').
	self assert: (CBLibrary is: 'herge' oneEditFrom: 'hergex').
	self deny: (CBLibrary is: 'herge' oneEditFrom: 'herge').
	self deny: (CBLibrary is: 'uderzo, albert' oneEditFrom: 'uderzo, marcel').
	self deny: (CBLibrary is: 'abc' oneEditFrom: 'abcde').
	self deny: (CBLibrary is: 'abcd' oneEditFrom: 'bacd')
]

{ #category : 'tests - authors' }
CBLibraryTest >> testMergeAuthorIntoKeepsTheAuthorsOrder [

	| album herge herge2 |
	album := self albumNumber: 1 by: #( 'Herge' 'Jacobs' ).
	herge := library authorNamed: 'Herge'.
	herge2 := library authorNamed: 'Hergé'.
	library mergeAuthor: herge into: herge2.
	self assert: (album authors collect: [ :each | each name ] as: Array) equals: #( 'Hergé' 'Jacobs' ).
	self deny: (library hasAuthorNamed: 'Herge')
]

{ #category : 'tests - authors' }
CBLibraryTest >> testMergedAuthorKnowsTheAuthorItWasMergedInto [

	| herge herge2 |
	herge := library authorNamed: 'Herge'.
	herge2 := library authorNamed: 'Hergé'.
	self assert: herge current identicalTo: herge.
	library mergeAuthor: herge into: herge2.
	self assert: herge current identicalTo: herge2.
	library mergeAuthor: herge2 into: (library authorNamed: 'Remi, Georges').
	self assert: herge current identicalTo: (library authorNamed: 'Remi, Georges')
]

{ #category : 'tests' }
CBLibraryTest >> testNextEntryNumber [

	self assert: library nextEntryNumber equals: 1.
	library addAlbum: (CBAlbum new
			 series: (library seriesNamed: 'Gaston');
			 entryNumber: 7;
			 yourself).
	self assert: library nextEntryNumber equals: 8
]

{ #category : 'tests' }
CBLibraryTest >> testNormalize [

	self assert: (CBLibrary normalize: '  Gaston ') equals: 'gaston'
]

{ #category : 'tests' }
CBLibraryTest >> testRebuildProjectionsCreatesOnePerTag [

	| gaston watchmen |
	(library seriesNamed: 'Gaston')
		addTag: #belgian;
		addTag: #humor.
	(library seriesNamed: 'Watchmen') addTag: #usa.
	gaston := library addAlbum: (CBAlbum new
			           series: (library seriesNamed: 'Gaston');
			           yourself).
	watchmen := library addAlbum: (CBAlbum new
			             series: (library seriesNamed: 'Watchmen');
			             yourself).
	library rebuildProjections.
	self assert: library projections keys asSet equals: #( #belgian #humor #usa ) asSet.
	self assert: (library projectionNamed: 'usa') albums asArray equals: { watchmen }.
	self assert: (library projectionNamed: #belgian) albums asArray equals: { gaston }.
	self assert: (library projectionNamed: #usa) source identicalTo: library owned
]

{ #category : 'tests' }
CBLibraryTest >> testRegistriesAreUniqueByNormalizedName [

	self assert: (library seriesNamed: 'Gaston') identicalTo: (library seriesNamed: ' gaston ').
	self assert: (library authorNamed: 'Franquin') identicalTo: (library authorNamed: 'FRANQUIN').
	self assert: (library publisherNamed: 'Dupuis') identicalTo: (library publisherNamed: 'dupuis ').
	self assert: (library seriesNamed: ' gaston ') name equals: 'Gaston'.
	self assert: library allSeries size equals: 1.
	self assert: library allAuthors size equals: 1.
	self assert: library allPublishers size equals: 1
]

{ #category : 'tests' }
CBLibraryTest >> testRemoveAlbumUnregistersFromSeries [

	| album |
	album := library addAlbum: (CBAlbum new
			          series: (library seriesNamed: 'Gaston');
			          yourself).
	library removeAlbum: album.
	self deny: (library owns: album).
	self assert: (library seriesNamed: 'Gaston') albums isEmpty
]

{ #category : 'tests - authors' }
CBLibraryTest >> testRemoveAuthorRemovesItFromItsAlbums [

	| asterix goscinny uderzo album |
	asterix := library seriesNamed: 'Astérix'.
	goscinny := library authorNamed: 'Goscinny'.
	uderzo := library authorNamed: 'Uderzo'.
	album := CBAlbum new
		         series: asterix;
		         number: 1;
		         yourself.
	album
		addAuthor: goscinny;
		addAuthor: uderzo.
	library addAlbum: album.
	library removeAuthor: goscinny.
	self deny: (library hasAuthorNamed: 'Goscinny').
	self assert: album authors asArray equals: { uderzo }
]

{ #category : 'tests' }
CBLibraryTest >> testRemoveSeriesRemovesItsAlbums [

	| asterix gaston |
	asterix := library seriesNamed: 'Astérix'.
	gaston := library seriesNamed: 'Gaston'.
	library addAlbum: (CBAlbum new
			 series: asterix;
			 number: 1;
			 yourself).
	library addAlbum: (CBAlbum new
			 series: asterix;
			 number: 2;
			 yourself).
	library addAlbum: (CBAlbum new
			 series: gaston;
			 number: 1;
			 yourself).
	library removeSeries: asterix.
	self deny: (library hasSeriesNamed: 'Astérix').
	self assert: library owned size equals: 1.
	library owned albums do: [ :each | self assert: each series identicalTo: gaston ].
	self assertEmpty: asterix albums
]

{ #category : 'tests - authors' }
CBLibraryTest >> testRemoveUnusedAuthors [

	self albumNumber: 1 by: #( 'Uderzo, Albert' ).
	library authorNamed: 'Nobody'.
	library removeUnusedAuthors.
	self assert: (library allAuthors collect: [ :each | each name ] as: Array) equals: #( 'Uderzo, Albert' )
]

{ #category : 'tests - authors' }
CBLibraryTest >> testRenameAuthorFixesAllItsAlbums [

	| typo one two |
	one := self albumNumber: 1 by: #( 'Gosciny, René' ).
	two := self albumNumber: 2 by: #( 'Gosciny, René' ).
	typo := library authorNamed: 'Gosciny, René'.
	self assert: (library renameAuthor: typo lastName: 'Goscinny' firstName: 'René') identicalTo: typo.
	self assert: typo name equals: 'Goscinny, René'.
	self assert: one authors first identicalTo: typo.
	self assert: two authors first identicalTo: typo.
	self assert: (library authorNamed: 'Goscinny, René') identicalTo: typo.
	self deny: (library hasAuthorNamed: 'Gosciny, René')
]

{ #category : 'tests - authors' }
CBLibraryTest >> testRenameAuthorToAnExistingNameMergesThem [

	| typo right both onlyTypo |
	both := self albumNumber: 1 by: #( 'Gosciny' 'Goscinny, René' ).
	onlyTypo := self albumNumber: 2 by: #( 'Gosciny' ).
	typo := library authorNamed: 'Gosciny'.
	right := library authorNamed: 'Goscinny, René'.
	self assert: (library renameAuthor: typo lastName: 'Goscinny' firstName: 'René') identicalTo: right.
	self assert: both authors asArray equals: { right }.
	self assert: onlyTypo authors asArray equals: { right }.
	self deny: (library hasAuthorNamed: 'Gosciny').
	self assert: library allAuthors asArray equals: { right }
]

{ #category : 'tests' }
CBLibraryTest >> testSTONDoesNotSaveProjections [

	| contents |
	(library seriesNamed: 'Gaston') addTag: #belgian.
	library rebuildProjections.
	contents := STON toString: library.
	self deny: (contents includesSubstring: 'CBProjection')
]

{ #category : 'tests' }
CBLibraryTest >> testSTONRoundTrip [

	| file loaded gaston nine |
	(library seriesNamed: 'Gaston') addTag: #belgian.
	nine := library addAlbum: (CBAlbum new
			         series: (library seriesNamed: 'Gaston');
			         publisher: (library publisherNamed: 'Dupuis');
			         number: 9;
			         yourself).
	nine addAuthor: (library authorNamed: 'Franquin').
	library addAlbum: (CBAlbum new
			 series: (library seriesNamed: 'Gaston');
			 publisher: (library publisherNamed: 'Dupuis');
			 number: 10;
			 yourself).
	library addWanted: (CBWantedAlbum seriesName: 'Gaston' number: 11).
	library rebuildProjections.
	file := FileSystem memory root / 'library.ston'.
	library exportSTONTo: file.
	loaded := CBLibrary fromSTONFile: file.
	gaston := loaded seriesNamed: 'Gaston'.
	self assert: loaded owned size equals: 2.
	self assert: loaded wanted size equals: 1.
	self assert: gaston albums size equals: 2.
	self assert: (loaded owned albums allSatisfy: [ :each | each series == gaston ]).
	self assert: loaded owned albums first publisher identicalTo: (loaded publisherNamed: 'Dupuis').
	self assert: loaded owned albums first authors first identicalTo: (loaded authorNamed: 'Franquin').
	self assert: (loaded projectionNamed: #belgian) size equals: 2
]

{ #category : 'tests' }
CBLibraryTest >> testSearchNormalize [

	self assert: (CBLibrary searchNormalize: '  Astérix ') equals: 'asterix'.
	self assert: (CBLibrary searchNormalize: 'Héroïne Œuvre Ça') equals: 'heroine oeuvre ca'
]

{ #category : 'tests' }
CBLibraryTest >> testSearchNormalizeDoesNotChangeRegistryIdentity [

	library authorNamed: 'Hergé'.
	self deny: (library hasAuthorNamed: 'Herge')
]

{ #category : 'tests - authors' }
CBLibraryTest >> testSuspectedDuplicateAuthors [

	| names |
	#( 'Hergé' 'Herge' 'Goscinny, René' 'Goscinny' 'Gosciny, René' 'Franquin' 'Uderzo, Albert' 'Uderzo, Marcel' ) do: [ :each |
		library authorNamed: each ].
	names := library suspectedDuplicateAuthors collect: [ :group | group collect: [ :each | each name ] as: Set ] as: Set.
	self assert: names equals: {
			#( 'Hergé' 'Herge' ) asSet.
			#( 'Goscinny, René' 'Goscinny' 'Gosciny, René' ) asSet } asSet
]

{ #category : 'tests - authors' }
CBLibraryTest >> testSuspectedDuplicatesWithAMisspelledLastNameAndAMissingFirstName [

	library authorNamed: 'Goscinny'.
	library authorNamed: 'Gosciny, René'.
	library authorNamed: 'Uderzo, Albert'.
	library authorNamed: 'Uderso, Marcel'.
	library authorNamed: 'Morris, Maurice'.
	library authorNamed: 'Morris, Maurise'.
	self
		assert: (library suspectedDuplicateAuthors collect: [ :group | group collect: [ :each | each name ] as: Array ] as: Array)
		equals: #( #( 'Goscinny' 'Gosciny, René' ) #( 'Morris, Maurice' 'Morris, Maurise' ) )
]

{ #category : 'tests' }
CBLibraryTest >> testUnknownPublisher [

	self assert: library unknownPublisher isUnknown.
	self assert: library unknownPublisher identicalTo: library unknownPublisher
]

{ #category : 'tests' }
CBLibraryTest >> testUpdateWithMovesAlbumToNewSeries [

	| gaston spirou album |
	gaston := library seriesNamed: 'Gaston'.
	spirou := library seriesNamed: 'Spirou'.
	album := library addAlbum: (CBAlbum new
			          series: gaston;
			          yourself).
	library update: album with: [ :each |
			each
				title: 'Z comme Zorglub';
				series: spirou ].
	self assert: album title equals: 'Z comme Zorglub'.
	self assert: gaston albums isEmpty.
	self assert: (spirou albums includes: album).
	self assert: (library owns: album)
]

{ #category : 'tests' }
CBLibraryTest >> testUpdateWithSameSeriesKeepsAlbumOnce [

	| gaston album |
	gaston := library seriesNamed: 'Gaston'.
	album := library addAlbum: (CBAlbum new
			          series: gaston;
			          yourself).
	library update: album with: [ :each | each number: 3 ].
	self assert: gaston albums size equals: 1
]

{ #category : 'tests' }
CBLibraryTest >> testWantedIsIndependentFromOwned [

	library addWanted: (CBWantedAlbum seriesName: 'Gaston' number: 10).
	self 
		assert: library wanted size 
		equals: 1.
	self assert: library owned isEmpty.
	self deny: (library hasSeriesNamed: 'Gaston')
]

{ #category : 'tests' }
CBLibraryTest >> testXMLRoundTrip [

	| file loaded |
	(library seriesNamed: 'Gaston') addTag: #belgian.
	library addAlbum: (CBAlbum new
			 series: (library seriesNamed: 'Gaston');
			 number: 9;
			 yourself).
	library addWanted: (CBWantedAlbum seriesName: 'Gaston' number: 10).
	file := FileSystem memory root / 'library.xml'.
	library exportXMLTo: file.
	
	loaded := CBLibrary fromXMLFile: file.
	self assert: loaded owned size equals: 1.
	self assert: loaded wanted size equals: 1.
	self assert: ((loaded seriesNamed: 'Gaston') hasTag: #belgian).
	self assert: (loaded projectionNamed: #belgian) size equals: 1
]
