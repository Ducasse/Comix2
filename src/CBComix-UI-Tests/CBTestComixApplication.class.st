"
I am a CBComixApplication for tests: I never open dialogs. I record the confirmations and informations asked, and answer confirmations with a fixed answer.

Responsibility:
- replace modal dialogs so that presenters can be driven headless.

Collaborators:
- CBComixUITestCase and its subclasses.

Public API and Key Messages:
	app := CBTestComixApplication on: aLibrary.
	app confirmAnswer: false.
	app messages. ""the texts shown to the user""

Internal Representation:
	confirmAnswer: <Boolean> the answer to every confirmation (true by default)
	messages: <OrderedCollection of String> the confirmations and informations asked
"
Class {
	#name : 'CBTestComixApplication',
	#superclass : 'CBComixApplication',
	#instVars : [
		'confirmAnswer',
		'messages'
	],
	#category : 'CBComix-UI-Tests-Support',
	#package : 'CBComix-UI-Tests',
	#tag : 'Support'
}

{ #category : 'dialogs' }
CBTestComixApplication >> confirm: aString [

	messages add: aString.
	^ confirmAnswer
]

{ #category : 'accessing' }
CBTestComixApplication >> confirmAnswer: aBoolean [

	confirmAnswer := aBoolean
]

{ #category : 'dialogs' }
CBTestComixApplication >> inform: aString [

	messages add: aString
]

{ #category : 'initialization' }
CBTestComixApplication >> initialize [

	super initialize.
	confirmAnswer := true.
	messages := OrderedCollection new
]

{ #category : 'accessing' }
CBTestComixApplication >> messages [

	^ messages
]
