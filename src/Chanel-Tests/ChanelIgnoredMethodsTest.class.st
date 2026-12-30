Class {
	#name : 'ChanelIgnoredMethodsTest',
	#superclass : 'ChanelAbstractCleanerTest',
	#category : 'Chanel-Tests-Core',
	#package : 'Chanel-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
ChanelIgnoredMethodsTest >> runCleaner [

	self runCleaners: { ChanelMethodAliasesCleaner }
]

{ #category : 'running' }
ChanelIgnoredMethodsTest >> runCleaners: aCollectionOfCleaners [

	Chanel perfume: { package } using: aCollectionOfCleaners
]

{ #category : 'running' }
ChanelIgnoredMethodsTest >> setUp [

	super setUp.
	class := self createDefaultClass
]

{ #category : 'tests' }
ChanelIgnoredMethodsTest >> testIgnoreAllCleaners [

	self denyIsRewritten: '<ignoreChanel> ^ self bar notNil'
]

{ #category : 'tests' }
ChanelIgnoredMethodsTest >> testIgnoreInTrait [

	class := self createDefaultTrait.
	self denyIsRewritten: '<ignoreChanel> ^ self bar notNil'
]

{ #category : 'tests' }
ChanelIgnoredMethodsTest >> testIgnoreOnClassSide [

	class := class class.
	self denyIsRewritten: '<ignoreChanel> ^ self bar notNil'
]

{ #category : 'tests' }
ChanelIgnoredMethodsTest >> testIgnoreOneCleaner [

	self denyIsRewritten: '<ignoreChanelCleaners: #( ChanelMethodAliasesCleaner )> ^ self bar notNil'
]

{ #category : 'tests' }
ChanelIgnoredMethodsTest >> testIgnoreOneCleanerRunsTheOthers [

	class compile: 'foo <ignoreChanelCleaners: #( ChanelProtocolsCleaner )> ^ self bar notNil'.

	self runCleaner.

	self assert: ((class >> #foo) sourceCode includesSubstring: 'isNotNil')
]

{ #category : 'tests' }
ChanelIgnoredMethodsTest >> testIgnoreOneMethodCleansTheOthers [

	class
		compile: 'ignored <ignoreChanel> ^ self bar notNil';
		compile: 'cleaned ^ self bar notNil'.

	self runCleaner.

	self assert: ((class >> #ignored) sourceCode includesSubstring: 'notNil').
	self assert: ((class >> #cleaned) sourceCode includesSubstring: 'isNotNil')
]

{ #category : 'tests' }
ChanelIgnoredMethodsTest >> testIgnoredMethodIsNotClassified [

	class compile: 'initialize <ignoreChanel> super initialize'.

	self runCleaners: { ChanelClassifyUnclassifiedMethodsCleaner }.

	self assert: (class >> #initialize) protocolName equals: #'as yet unclassified'
]

{ #category : 'tests' }
ChanelIgnoredMethodsTest >> testIgnoredMethodKeepsItsProtocol [

	class compile: 'initialize <ignoreChanel> super initialize' classified: 'custom'.

	self runCleaners: { ChanelProtocolsCleaner }.

	self assert: (class >> #initialize) protocolName equals: #custom
]

{ #category : 'tests' }
ChanelIgnoredMethodsTest >> testIgnoredOverrideKeepsItsProtocol [

	| subclass |
	subclass := self createSubclassOf: class named: #ChanelIgnoredMethodsTestFakeSubclass.
	class compile: 'foo ^ 1' classified: 'accessing'.
	subclass compile: 'foo <ignoreChanel> ^ 2' classified: 'custom'.

	self runCleaners: { ChanelProtocolOfOverridesCleaner }.

	self assert: (subclass >> #foo) protocolName equals: #custom
]

{ #category : 'tests' }
ChanelIgnoredMethodsTest >> testLiteralInIgnoredMethodProtectsVariable [

	class := class classInstaller make: [ :builder |
			         builder
				         superclass: Object;
				         name: class name;
				         slots: #( namedVariable );
				         package: package name ].
	class compile: 'foo <ignoreChanel> ^ self instVarNamed: #namedVariable'.

	self runCleaners: { ChanelUnusedVariablesCleaner }.

	self assert: (class hasSlotNamed: #namedVariable)
]
