Class {
	#name : 'BaselineOfComix',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfComix',
	#package : 'BaselineOfComix'
}

{ #category : 'baselines' }
BaselineOfComix >> baseline: spec [
	<baseline>
	spec for: #common do: [
		spec
			baseline: 'XMLParser'
			with: [ spec repository: 'github://pharo-contributions/XML-XMLParser:v3.6.3/src' ].

		spec
			package: 'CBComix' with: [ spec requires: #( 'XMLParser' ) ];
			package: 'CBComix-Tests' with: [ spec requires: #( 'CBComix' ) ];
			package: 'CBComix-UI' with: [ spec requires: #( 'CBComix' ) ];
			package: 'CBComix-UI-Tests' with: [ spec requires: #( 'CBComix-UI' ) ].

		spec
			group: 'Core' with: #( 'CBComix' 'CBComix-UI' );
			group: 'Tests' with: #( 'CBComix-Tests' 'CBComix-UI-Tests' );
			group: 'default' with: #( 'Core' 'Tests' ) ]
]
