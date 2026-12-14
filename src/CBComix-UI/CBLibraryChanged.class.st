"
I am announced by CBComixApplication after each action that changed the library (album created, saved or removed).

Responsibility:
- tell the open windows that they should refresh what they display.

Collaborators:
- CBComixApplication announces me; CBLookupPresenter and CBSeriesPresenter subscribe to me.

Public API and Key Messages:
	app announcer when: CBLibraryChanged do: [ :ann | self refresh ] for: self

Internal Representation:
I carry no data: windows simply recompute their content.
"
Class {
	#name : 'CBLibraryChanged',
	#superclass : 'Announcement',
	#category : 'CBComix-UI-Application',
	#package : 'CBComix-UI',
	#tag : 'Application'
}
