"
I am a minimal reader for the flat XML format of the collection, so that no XML parser is needed.

`elementsIn:` answers, for each element, an association from its tag name to a Dictionary of its attributes. Nesting and text are ignored; processing instructions, comments and closing tags are skipped.

## Examples

```
CBFlatManualXMLReader exampleElements
```

## Design Rationale

- The collection files contain only empty elements with attributes, one per album. A full XML parser would add a dependency for no gain.
- I also own the encoding of attribute values (`encode:` and `decode:` on the class side), so that `CBXMLExporter` and I agree on the escaped characters.

## Usage

`CBXMLImporter>>importString:` creates me and sends `elementsIn:`. I hold no state and can be reused.

## Invariants and Assumptions

- Attribute values are quoted, with single or double quotes. Other XML features (CDATA, character references other than the five predefined entities, nested elements) are not supported.
"
Class {
	#name : 'CBFlatManualXMLReader',
	#superclass : 'Object',
	#category : 'CBComix-ImportExport',
	#package : 'CBComix',
	#tag : 'ImportExport'
}

{ #category : 'encoding' }
CBFlatManualXMLReader class >> decode: aString [

	^ ((((aString copyReplaceAll: '&quot;' with: '"') copyReplaceAll: '&apos;' with: '''') copyReplaceAll: '&lt;' with: '<')
		   copyReplaceAll: '&gt;'
		   with: '>') copyReplaceAll: '&amp;' with: '&'
]

{ #category : 'encoding' }
CBFlatManualXMLReader class >> encode: aString [

	^ (((aString copyReplaceAll: '&' with: '&amp;') copyReplaceAll: '<' with: '&lt;') copyReplaceAll: '>' with: '&gt;')
		  copyReplaceAll: '"'
		  with: '&quot;'
]

{ #category : 'examples' }
CBFlatManualXMLReader class >> exampleElements [
	"Inspect the elements read from the XML of the sample library: one association per element."

	<example>
	^ (self instanceDefault elementsIn: CBXMLExporter instanceSample contents) inspect
]

{ #category : 'instances' }
CBFlatManualXMLReader class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : 'reading' }
CBFlatManualXMLReader >> elementsIn: aString [

	| elements stream |
	elements := OrderedCollection new.
	stream := aString readStream.
	[ stream skipTo: $< ] whileTrue: [
			('?/!' includes: stream peek)
				ifTrue: [ stream skipTo: $> ]
				ifFalse: [ elements add: (self readElementFrom: stream) ] ].
	^ elements
]

{ #category : 'private' }
CBFlatManualXMLReader >> isNameEnd: aCharacter [

	^ aCharacter isSeparator or: [ '=/>' includes: aCharacter ]
]

{ #category : 'private' }
CBFlatManualXMLReader >> readElementFrom: aStream [

	| tagName attributes |
	tagName := self readNameFrom: aStream.
	attributes := Dictionary new.
	[
		aStream skipSeparators.
		aStream atEnd or: [ '/>' includes: aStream peek ] ] whileFalse: [
			| key quote |
			key := self readNameFrom: aStream.
			key ifEmpty: [ aStream next ] ifNotEmpty: [
					aStream skipSeparators.
					aStream next.
					aStream skipSeparators.
					quote := aStream next.
					attributes at: key put: (self class decode: (aStream upTo: quote)) ] ].
	aStream skipTo: $>.
	^ tagName -> attributes
]

{ #category : 'private' }
CBFlatManualXMLReader >> readNameFrom: aStream [

	^ String streamContents: [ :out |
		  [ aStream atEnd or: [ self isNameEnd: aStream peek ] ] whileFalse: [ out nextPut: aStream next ] ]
]
