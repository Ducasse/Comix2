"
I test `CBAuthor`. Its uniqueness per name is covered by `CBLibraryTest`.
"
Class {
	#name : 'CBAuthorTest',
	#superclass : 'TestCase',
	#category : 'CBComix-Tests-Core',
	#package : 'CBComix-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
CBAuthorTest >> testDefaultNameIsEmpty [

	self assertEmpty: CBAuthor new name.
	self assertEmpty: CBAuthor new lastName.
	self assertEmpty: CBAuthor new firstName
]

{ #category : 'tests' }
CBAuthorTest >> testDisplayString [

	self assert: (CBAuthor named: 'Goscinny, René') displayString equals: 'Goscinny, René'
]

{ #category : 'tests' }
CBAuthorTest >> testLastNameFirstName [

	| author |
	author := CBAuthor lastName: 'Goscinny' firstName: 'René'.
	self assert: author name equals: 'Goscinny, René'.
	self assert: (CBAuthor lastName: 'Franquin' firstName: '') name equals: 'Franquin'
]

{ #category : 'tests' }
CBAuthorTest >> testNameOf [

	self assert: (CBAuthor nameOfLastName: ' Goscinny ' firstName: ' René ') equals: 'Goscinny, René'.
	self assert: (CBAuthor nameOfLastName: 'Franquin' firstName: '  ') equals: 'Franquin'
]

{ #category : 'tests' }
CBAuthorTest >> testNamedLastCommaFirst [

	| author |
	author := CBAuthor named: 'Abouet ,  Marguerite'.
	self assert: author lastName equals: 'Abouet'.
	self assert: author firstName equals: 'Marguerite'.
	self assert: author name equals: 'Abouet, Marguerite'
]

{ #category : 'tests' }
CBAuthorTest >> testNamedWithoutFirstName [

	| author |
	author := CBAuthor named: ' Van Hamme '.
	self assert: author lastName equals: 'Van Hamme'.
	self assertEmpty: author firstName.
	self assert: author name equals: 'Van Hamme'
]

{ #category : 'tests' }
CBAuthorTest >> testNamesInSplitsOnAnd [

	self assert: (CBAuthor namesIn: 'Mignola, Mike and Arcudi, John') equals: #( 'Mignola, Mike' 'Arcudi, John' ).
	self assert: (CBAuthor namesIn: ' Hermann  and Yves ') equals: #( 'Hermann' 'Yves' ).
	self assert: (CBAuthor namesIn: 'Franquin') equals: #( 'Franquin' ).
	self assertEmpty: (CBAuthor namesIn: '  ')
]

{ #category : 'tests' }
CBAuthorTest >> testPrintOn [

	self assert: (CBAuthor named: 'Goscinny, René') printString equals: 'a CBAuthor (Goscinny, René)'
]
