"
Description
--------------------

I am a cleaner that removes useless spaces at the end of lines and final dots of methods.

I run only if the user selects me, because I change methods for their layout only.
"
Class {
	#name : 'ChanelCondenseMethodsCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Pharo11Plus-Cleaners',
	#package : 'Chanel-Pharo11Plus',
	#tag : 'Cleaners'
}

{ #category : 'testing' }
ChanelCondenseMethodsCleaner class >> isEnabledByDefault [

	^ false
]

{ #category : 'cleaning' }
ChanelCondenseMethodsCleaner >> clean [

	self configuration localMethods do: [ :method |
			| condensedSource |
			condensedSource := ReMethodSourceCleaner clean: method sourceCode.
			condensedSource = method sourceCode ifFalse: [ method origin compile: condensedSource ] ]
]
