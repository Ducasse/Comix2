"
I test `CBSeriesLine`: album, missing-range and heading lines and the range text.
"
Class {
	#name : 'CBSeriesLineTest',
	#superclass : 'TestCase',
	#category : 'CBComix-UI-Tests-Tests',
	#package : 'CBComix-UI-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
CBSeriesLineTest >> testAlbumLine [

	| album line found |
	album := CBAlbum new
		         number: 3;
		         title: 'Le Tour de Gaule';
		         yourself.
	line := CBSeriesLine album: album.
	self assert: line label equals: '3 - Le Tour de Gaule'.
	self deny: line isPlaceholder.
	line withAlbumDo: [ :each | found := each ].
	self assert: found identicalTo: album
]

{ #category : 'tests' }
CBSeriesLineTest >> testHasAlbum [

	| album |
	album := CBAlbum new
		         series: (CBSeries named: 'Gaston');
		         number: 1;
		         yourself.
	self assert: ((CBSeriesLine album: album) hasAlbum: album).
	self deny: ((CBSeriesLine album: album) hasAlbum: CBAlbum new).
	self deny: ((CBSeriesLine missing: (2 to: 3)) hasAlbum: album)
]

{ #category : 'tests' }
CBSeriesLineTest >> testHeadingLine [

	| line |
	line := CBSeriesLine heading: 'unnumbered'.
	self assert: line label equals: '— unnumbered —'.
	self assert: line isPlaceholder
]

{ #category : 'tests' }
CBSeriesLineTest >> testMissingLine [

	| line |
	line := CBSeriesLine missing: (9 to: 11).
	self assert: line label equals: '— 9–11 missing —'.
	self assert: line isPlaceholder.
	line withAlbumDo: [ :each | self fail ]
]

{ #category : 'tests' }
CBSeriesLineTest >> testRangeText [

	self assert: (CBSeriesLine rangeText: (7 to: 7)) equals: '7'.
	self assert: (CBSeriesLine rangeText: (9 to: 11)) equals: '9–11'
]

{ #category : 'tests' }
CBSeriesLineTest >> testUnnumberedAlbumLine [

	self
		assert: (CBSeriesLine album: (CBAlbum new
					  title: 'Hors série';
					  yourself)) label
		equals: 'Hors série'
]
