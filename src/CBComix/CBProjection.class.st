"
I am a named view on another album container: my albums are the albums of my source that satisfy my rule, a one-argument block. See `CBAlbumContainer` for the shared protocol and who creates projections.

## Examples

```
CBProjection exampleBelgianAlbums
```

## Design Rationale

- I store no album: `albums` recomputes them from my source each time. So my albums are the very same objects as in my source, and I follow every change of the source without being notified.
- The trade-off is that each query enumerates the whole source; this is fine for a personal library.

## Usage

My source may be another projection. A projection without source and rule (`CBProjection new`) answers no album: its source is an empty `CBBookCollection` and its rule keeps everything.

My rule is a block, so I cannot be saved: `CBLibrary` does not persist its projections and rebuilds them from the series tags.
"
Class {
	#name : 'CBProjection',
	#superclass : 'CBAlbumContainer',
	#instVars : [
		'source',
		'rule'
	],
	#category : 'CBComix-Core',
	#package : 'CBComix',
	#tag : 'Core'
}

{ #category : 'examples' }
CBProjection class >> exampleBelgianAlbums [
	"Inspect the albums a projection keeps from its source: only Gaston 1."

	<example>
	^ self instanceSample albums inspect
]

{ #category : 'instances' }
CBProjection class >> instanceSample [
	"The Belgian albums of the sample collection."

	<sampleInstance>
	^ self named: 'belgian' on: CBBookCollection instanceSample rule: [ :album | album hasTag: #belgian ]
]

{ #category : 'instance creation' }
CBProjection class >> named: aString on: aContainer rule: aBlock [

	^ self new
		  name: aString;
		  source: aContainer;
		  rule: aBlock;
		  yourself
]

{ #category : 'accessing' }
CBProjection >> albums [

	^ source select: rule
]

{ #category : 'initialization' }
CBProjection >> initialize [

	super initialize.
	source := CBBookCollection new.
	rule := [ :album | true ]
]

{ #category : 'accessing' }
CBProjection >> rule [

	^ rule
]

{ #category : 'accessing' }
CBProjection >> rule: aBlock [

	rule := aBlock
]

{ #category : 'accessing' }
CBProjection >> source [

	^ source
]

{ #category : 'accessing' }
CBProjection >> source: aContainer [

	source := aContainer
]
