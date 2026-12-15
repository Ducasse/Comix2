"
I import albums and wanted albums from the XML format into a `CBLibrary`.

I read both the historical format (BD.xxx.xml files) and the format written by `CBXMLExporter` (format=""2"" on the Base element). Each element read by `CBFlatManualXMLReader` is dispatched by its tag name (`handlers`): Base sets the format, bd adds a `CBAlbum`, wanted adds a `CBWantedAlbum`; other elements are ignored.

## Examples

```
CBXMLImporter exampleRoundTrip
```

## Design Rationale

- I add to the library I am given and never empty it: importing the same file twice duplicates every album. To replace a library, import into a new one (`CBLibrary class>>fromXMLFile:`).
- Series, publishers and authors are resolved through the registries of the library, so entries of the same series share one `CBSeries`. A series is complete as soon as one of its entries says so.
- Missing or malformed attributes take default values (empty text, 0 for numbers, today for the entry date) rather than failing: the historical files are not regular.

## Usage

`CBLibrary class>>fromXMLFile:` creates me on a new library and sends `importFile:`; it is used by `CBComixApplication>>importXMLFile:`. `importString:` rebuilds the projections of the library at the end. An importer is meant for one import: it remembers the format of the file it read.

## Implementation Notes

- Authors: in format 2, and in historical entries containing a comma, authors are separated by ' and '. Other historical entries are split on spaces, a best guess that splits a first name from a last name.
"
Class {
	#name : 'CBXMLImporter',
	#superclass : 'Object',
	#instVars : [
		'library',
		'format'
	],
	#category : 'CBComix-ImportExport',
	#package : 'CBComix',
	#tag : 'ImportExport'
}

{ #category : 'examples' }
CBXMLImporter class >> exampleRoundTrip [
	"Import the XML written for the sample library into an empty library and inspect the result."

	<example>
	| importer |
	importer := self instanceOnEmptyLibrary.
	importer importString: CBXMLExporter instanceSample contents.
	^ importer library inspect
]

{ #category : 'instances' }
CBXMLImporter class >> instanceOnEmptyLibrary [

	<sampleInstance>
	^ self on: CBLibrary new
]

{ #category : 'instance creation' }
CBXMLImporter class >> on: aLibrary [

	^ self new
		  library: aLibrary;
		  yourself
]

{ #category : 'parsing' }
CBXMLImporter >> authorNamesFrom: aString [
	"Answer the author names of an authors attribute, separated by ' and '. Historical files without ' and ' nor comma separate them by spaces"

	(format = '2' or: [ (aString includesSubstring: ',') or: [ aString includesSubstring: ' and ' ] ]) ifFalse: [
		^ aString substrings ].
	^ CBAuthor namesIn: aString
]

{ #category : 'parsing' }
CBXMLImporter >> dateFrom: aString [

	| parts |
	parts := aString substrings.
	parts size = 3 ifFalse: [ ^ Date today ].
	^ Date year: parts third asNumber month: (Date indexOfMonth: parts second) day: parts first asNumber
]

{ #category : 'accessing' }
CBXMLImporter >> format [

	^ format
]

{ #category : 'private' }
CBXMLImporter >> handlers [

	^ Dictionary newFrom: {
			  ('Base' -> #importBase:).
			  ('bd' -> #importAlbum:).
			  ('wanted' -> #importWanted:) }
]

{ #category : 'importing' }
CBXMLImporter >> importAlbum: attributes [

	| series album |
	series := library seriesNamed: (attributes at: 'serie' ifAbsent: [ '' ]).
	(attributes at: 'serieComplete' ifAbsent: [ 'false' ]) = 'true' ifTrue: [ series isComplete: true ].
	(attributes at: 'tags' ifAbsent: [ '' ]) substrings do: [ :each | series addTag: each asSymbol ].
	album := CBAlbum new
		         title: (attributes at: 'title' ifAbsent: [ '' ]);
		         number: (self integerFrom: (attributes at: 'number' ifAbsent: [ '' ]));
		         year: (self integerFrom: (attributes at: 'year' ifAbsent: [ '' ]));
		         isOriginal: (attributes at: 'original' ifAbsent: [ 'true' ]) = 'true';
		         notes: (attributes at: 'notes' ifAbsent: [ '' ]);
		         entryNumber: (self integerFrom: (attributes at: 'entryNumber' ifAbsent: [ '' ]));
		         entryDate: (self dateFrom: (attributes at: 'entryCreationDate' ifAbsent: [ '' ]));
		         series: series;
		         publisher: (library publisherNamed: (attributes at: 'editor' ifAbsent: [ '' ]));
		         yourself.
	(self authorNamesFrom: (attributes at: 'authors' ifAbsent: [ '' ])) do: [ :each | album addAuthor: (library authorNamed: each) ].
	^ library addAlbum: album
]

{ #category : 'importing' }
CBXMLImporter >> importBase: attributes [

	format := attributes at: 'format' ifAbsent: [ '1' ]
]

{ #category : 'importing' }
CBXMLImporter >> importElement: anAssociation [

	self perform: (self handlers at: anAssociation key ifAbsent: [ ^ self ]) with: anAssociation value
]

{ #category : 'importing' }
CBXMLImporter >> importFile: aFileReference [

	self importString: aFileReference contents
]

{ #category : 'importing' }
CBXMLImporter >> importString: aString [

	(CBFlatManualXMLReader new elementsIn: aString) 
		do: [ :each | self importElement: each ].
	library rebuildProjections
]

{ #category : 'importing' }
CBXMLImporter >> importWanted: attributes [

	^ library addWanted: (CBWantedAlbum new
			   seriesName: (attributes at: 'seriesName' ifAbsent: [ '' ]);
			   number: (self integerFrom: (attributes at: 'number' ifAbsent: [ '' ]));
			   title: (attributes at: 'title' ifAbsent: [ '' ]);
			   notes: (attributes at: 'notes' ifAbsent: [ '' ]);
			   yourself)
]

{ #category : 'initialization' }
CBXMLImporter >> initialize [

	super initialize.
	format := '1'
]

{ #category : 'parsing' }
CBXMLImporter >> integerFrom: aString [

	^ (aString notEmpty and: [ aString allSatisfy: [ :each | each isDigit ] ])
		  ifTrue: [ aString asNumber ]
		  ifFalse: [ 0 ]
]

{ #category : 'accessing' }
CBXMLImporter >> library [

	^ library
]

{ #category : 'accessing' }
CBXMLImporter >> library: aLibrary [

	library := aLibrary
]
