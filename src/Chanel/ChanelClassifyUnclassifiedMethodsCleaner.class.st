"
Description
--------------------

I am a cleaner that tries to categorize via the method categorizer of the system unclassified methods.
"
Class {
	#name : 'ChanelClassifyUnclassifiedMethodsCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'reporting' }
ChanelClassifyUnclassifiedMethodsCleaner class >> describe: aCleanerReport on: aStream [

	aCleanerReport changes do: [ :change |
			aStream << '	' << change name << ' -> ' << change newState protocolName.
			aStream lf ]
]

{ #category : 'reporting' }
ChanelClassifyUnclassifiedMethodsCleaner class >> describeWorkLeftIn: aReport on: aStream [
	"The system does not know a protocol for all the methods."

	| unclassified |
	unclassified := aReport currentStates select: [ :state | state protocolName = #'as yet unclassified' and: [ (state method isIgnoredByCleaner: self) not ] ].
	unclassified ifEmpty: [ ^ self ].
	aStream << 'Methods still unclassified: ' << (', ' join: unclassified keys sorted).
	aStream lf
]

{ #category : 'accessing' }
ChanelClassifyUnclassifiedMethodsCleaner class >> group [

	^ #protocols
]

{ #category : 'accessing' }
ChanelClassifyUnclassifiedMethodsCleaner class >> requirements [
	^ { ChanelProtocolsCleaner }
]

{ #category : 'cleaning' }
ChanelClassifyUnclassifiedMethodsCleaner >> classify: aMethod [

	MethodClassifier classify: aMethod.
	aMethod protocolName = #'as yet unclassified' ifFalse: [ ('Method ' , aMethod printString , ' was categorized in ' , aMethod protocolName) record ]
]

{ #category : 'cleaning' }
ChanelClassifyUnclassifiedMethodsCleaner >> clean [

	self configuration definedClasses do: [ :class |
			{
				class.
				class class } do: [ :side |
					side uncategorizedSelectors
						reject: [ :selector | side >> selector isIgnoredByCleaner: self class ]
						thenDo: [ :selector | self classify: side >> selector ] ] ]
]
