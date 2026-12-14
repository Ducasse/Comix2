"
I am one line of the album list of CBSeriesPresenter: either an owned album, or a placeholder (a range of missing numbers, or the 'unnumbered' heading).

Responsibility:
- give the text to display,
- tell whether I am a placeholder (shown greyed, no action),
- give access to my album only when I have one.

Collaborators:
- CBSeriesPresenter builds me from a CBSeries; CBAlbum.

Public API and Key Messages:
	(CBSeriesLine album: anAlbum) label.
	(CBSeriesLine missing: (9 to: 11)) label. ""'— 9–11 missing —'""
	aLine withAlbumDo: [ :album | ... ]

Internal Representation:
	label: <String> the displayed text
	album: <CBAlbum> my album, only meaningful when isPlaceholder is false
	isPlaceholder: <Boolean>
"
Class {
	#name : 'CBSeriesLine',
	#superclass : 'Object',
	#instVars : [
		'label',
		'album',
		'isPlaceholder'
	],
	#category : 'CBComix-UI-Presenters',
	#package : 'CBComix-UI',
	#tag : 'Presenters'
}

{ #category : 'instance creation' }
CBSeriesLine class >> album: anAlbum [

	^ self new
		  setLabel: (anAlbum hasNumber
				   ifTrue: [ anAlbum number printString , ' - ' , anAlbum title ]
				   ifFalse: [ anAlbum title ])
		  album: anAlbum
		  placeholder: false
]

{ #category : 'instance creation' }
CBSeriesLine class >> heading: aString [

	^ self new setLabel: '— ' , aString , ' —' album: CBAlbum new placeholder: true
]

{ #category : 'instance creation' }
CBSeriesLine class >> missing: anInterval [

	^ self new setLabel: '— ' , (self rangeText: anInterval) , ' missing —' album: CBAlbum new placeholder: true
]

{ #category : 'printing' }
CBSeriesLine class >> rangeText: anInterval [
	"Answer '7' for (7 to: 7) and '9–11' for (9 to: 11)."

	^ anInterval first = anInterval last
		  ifTrue: [ anInterval first printString ]
		  ifFalse: [ anInterval first printString , '–' , anInterval last printString ]
]

{ #category : 'testing' }
CBSeriesLine >> isPlaceholder [

	^ isPlaceholder
]

{ #category : 'accessing' }
CBSeriesLine >> label [

	^ label
]

{ #category : 'printing' }
CBSeriesLine >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: label;
		nextPutAll: ')'
]

{ #category : 'initialization' }
CBSeriesLine >> setLabel: aString album: anAlbum placeholder: aBoolean [

	label := aString.
	album := anAlbum.
	isPlaceholder := aBoolean
]

{ #category : 'accessing' }
CBSeriesLine >> withAlbumDo: aBlock [
	"Evaluate aBlock with my album, unless I am a placeholder."

	isPlaceholder ifFalse: [ aBlock value: album ]
]
