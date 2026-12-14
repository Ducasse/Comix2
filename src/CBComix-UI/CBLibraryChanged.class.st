"
I am announced by `CBComixApplication` after each change it made to its library: album created, saved or removed, or library replaced by an import.

## Examples

```
CBLibraryChanged instanceDefault
```

## Design Rationale

- I carry no data: windows recompute what they show from the library. This is simpler than describing each change, and fast enough for a personal library.

## Usage

`CBComixApplication>>announceChange` creates and announces me. `CBLookupPresenter` and `CBSeriesPresenter` subscribe through `CBComixApplication>>whenLibraryChangedDo:for:` and refresh.
"
Class {
	#name : 'CBLibraryChanged',
	#superclass : 'Announcement',
	#category : 'CBComix-UI-Application',
	#package : 'CBComix-UI',
	#tag : 'Application'
}

{ #category : 'instances' }
CBLibraryChanged class >> instanceDefault [

	<sampleInstance>
	^ self new
]
