"
Description
--------------------

I am a cleaner moving the overrides to the protocol of the method they override, so that a method is in the same protocol in a whole hierarchy.

I use as references only the methods of the packages to clean. A method overriding one of another project, such as `Object>>#printOn:`, keeps its protocol because the project can have a better one.

The other cleaners of protocols run before me: a method they moved is the reference for its overrides.

If the method of the superclass is in a wrong protocol, its overrides follow it. In that case, fix the protocol in the superclass and run me again.
"
Class {
	#name : 'ChanelProtocolOfOverridesCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'reporting' }
ChanelProtocolOfOverridesCleaner class >> describe: aCleanerReport on: aStream [

	| moves |
	moves := aCleanerReport changes groupedBy: [ :change | self descriptionOf: change newState overriddenMethod ].
	moves keys sorted do: [ :overridden |
			| changes |
			changes := moves at: overridden.
			aStream << '	' << overridden << ' <- ' << (', ' join: (changes collect: [ :change | change oldState protocolName ] as: Set) asArray sorted) << ' (' << changes size printString << ')'.
			aStream lf ]
]

{ #category : 'reporting' }
ChanelProtocolOfOverridesCleaner class >> describeWorkLeftIn: aReport on: aStream [
	"The cleaner does not follow the protocols of methods that are not in the packages to clean, because they may not follow the conventions of the project."

	| overrides |
	overrides := aReport currentStates values select: [ :state | self isInAnotherProtocolThanItsOverriddenMethod: state notIn: aReport packages ].
	aStream << 'Overrides of methods outside of the packages, in another protocol: ' << overrides size printString.
	aStream lf.
	overrides := overrides groupedBy: [ :state | self descriptionOf: state overriddenMethod ].
	overrides keys sorted do: [ :overridden |
			aStream << '	' << overridden << ' <- ' << (', ' join: ((overrides at: overridden) collect: [ :state | state methodClass name , ' [' , state protocolName , ']' ]) asArray sorted).
			aStream lf ]
]

{ #category : 'reporting' }
ChanelProtocolOfOverridesCleaner class >> descriptionOf: aMethod [

	^ aMethod printString , ' [' , aMethod protocolName , ']'
]

{ #category : 'accessing' }
ChanelProtocolOfOverridesCleaner class >> group [

	^ #protocols
]

{ #category : 'reporting' }
ChanelProtocolOfOverridesCleaner class >> isInAnotherProtocolThanItsOverriddenMethod: aMethodState notIn: aCollectionOfPackages [

	| method overriddenMethod |
	method := aMethodState method.
	overriddenMethod := aMethodState overriddenMethod ifNil: [ ^ false ].
	(aCollectionOfPackages includes: overriddenMethod package) ifTrue: [ ^ false ].
	(method isExtension or: [ method isTestMethod or: [ overriddenMethod isExtension or: [ method isIgnoredByCleaner: self ] ] ]) ifTrue: [ ^ false ].
	^ overriddenMethod protocolName ~= aMethodState protocolName
]

{ #category : 'accessing' }
ChanelProtocolOfOverridesCleaner class >> requirements [

	^ {
		  ChanelProtocolsCleaner.
		  ChanelClassifyUnclassifiedMethodsCleaner }
]

{ #category : 'cleaning' }
ChanelProtocolOfOverridesCleaner >> clean [
	"We start with the superclasses because the protocol of an override can itself be the reference for the next classes of the hierarchy."

	| classes |
	classes := (self configuration definedClasses reject: #isTrait) asArray sort: [ :class1 :class2 | class1 allSuperclasses size <= class2 allSuperclasses size ].
	classes do: [ :class |
			class localMethods , class class localMethods
				reject: [ :method | method isExtension or: [ method isTestMethod or: [ method isIgnoredByCleaner: self class ] ] ]
				thenDo: [ :method | self cleanProtocolOf: method ] ]
]

{ #category : 'cleaning' }
ChanelProtocolOfOverridesCleaner >> cleanProtocolOf: aMethod [

	| overriddenMethod |
	overriddenMethod := (aMethod methodClass superclass ifNil: [ ^ self ]) lookupSelector: aMethod selector.
	overriddenMethod ifNil: [ ^ self ].
	(self isReference: overriddenMethod) ifTrue: [ aMethod ensureProtocol: overriddenMethod protocolName ]
]

{ #category : 'testing' }
ChanelProtocolOfOverridesCleaner >> isReference: aMethod [
	"The protocol of an extension is the name of a package. The protocol of a method that is not in the packages to clean may not follow the conventions of the project."

	^ (self configuration packages includes: aMethod package) and: [ aMethod isExtension not and: [ aMethod protocolName ~= #'as yet unclassified' ] ]
]
