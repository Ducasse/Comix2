"
I am the abstract superclass of the UI tests. setUp builds a small library (Astérix 1, 4, 9 and an unnumbered album by Goscinny and Uderzo, Gaston 1 by Franquin) served by a `CBTestComixApplication`, so that presenters are driven without opening windows or dialogs.
"
Class {
	#name : 'CBComixUITestCase',
	#superclass : 'TestCase',
	#instVars : [
		'library',
		'app',
		'asterix',
		'gaston',
		'asterix1',
		'asterix4',
		'asterix9',
		'asterixHorsSerie',
		'gaston1'
	],
	#category : 'CBComix-UI-Tests-Support',
	#package : 'CBComix-UI-Tests',
	#tag : 'Support'
}

{ #category : 'testing' }
CBComixUITestCase class >> isAbstract [

	^ self == CBComixUITestCase
]

{ #category : 'running' }
CBComixUITestCase >> addAlbumIn: aSeries number: anInteger title: aString authors: names [

	^ library addAlbum: (CBAlbum new
			   series: aSeries;
			   number: anInteger;
			   title: aString;
			   publisher: (library publisherNamed: 'Dargaud');
			   authors: (names collect: [ :each | library authorNamed: each ]);
			   entryNumber: library nextEntryNumber;
			   yourself)
]

{ #category : 'running' }
CBComixUITestCase >> setUp [

	super setUp.
	library := CBLibrary new.
	asterix := library seriesNamed: 'Astérix'.
	gaston := library seriesNamed: 'Gaston'.
	asterix1 := self
		            addAlbumIn: asterix
		            number: 1
		            title: 'Astérix le Gaulois'
		            authors: #( 'Goscinny' 'Uderzo' ).
	asterix4 := self
		            addAlbumIn: asterix
		            number: 4
		            title: 'Astérix gladiateur'
		            authors: #( 'Goscinny' 'Uderzo' ).
	asterix9 := self
		            addAlbumIn: asterix
		            number: 9
		            title: 'Astérix et les Normands'
		            authors: #( 'Goscinny' 'Uderzo' ).
	asterixHorsSerie := self
		                    addAlbumIn: asterix
		                    number: 0
		                    title: 'Le Livre d''Astérix le Gaulois'
		                    authors: #( 'Uderzo' ).
	gaston1 := self
		           addAlbumIn: gaston
		           number: 1
		           title: 'Gare aux gaffes'
		           authors: #( 'Franquin' ).
	app := CBTestComixApplication on: library
]
