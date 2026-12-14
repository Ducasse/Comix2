"
I am a `CBComixApplication` that never opens a dialog, so that presenters can be driven by tests without a user.

I answer every confirmation with a fixed answer (`confirmAnswer:`, true by default) and record the text of each confirmation and information asked (`messages`).

## Examples

```
CBTestComixApplication instanceDeclining
```

## Usage

`CBComixUITestCase>>setUp` creates me on its library with `on:`; its subclasses set the answer before the action they check and read `messages` afterwards.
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

{ #category : 'instances' }
CBTestComixApplication class >> instanceDeclining [
	"An application on the sample library that answers no to every confirmation."

	<sampleInstance>
	^ (self on: CBLibrary instanceSample)
		  confirmAnswer: false;
		  yourself
]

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
