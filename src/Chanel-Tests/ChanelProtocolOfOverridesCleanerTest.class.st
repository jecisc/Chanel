Class {
	#name : 'ChanelProtocolOfOverridesCleanerTest',
	#superclass : 'ChanelAbstractCleanerTest',
	#instVars : [
		'subclass'
	],
	#category : 'Chanel-Tests-Cleaners',
	#package : 'Chanel-Tests',
	#tag : 'Cleaners'
}

{ #category : 'running' }
ChanelProtocolOfOverridesCleanerTest >> setUp [

	super setUp.
	class := self createDefaultClass.
	subclass := self createSubclassOf: class named: #ChanelProtocolOfOverridesCleanerTestFakeSubclass
]

{ #category : 'tests' }
ChanelProtocolOfOverridesCleanerTest >> testDoesNotUpdateExtension [

	class compile: 'method ^ 1' classified: 'accessing'.
	subclass compile: 'method ^ 2' classified: self extensionProtocolName.

	self runCleaner.

	self assert: (subclass >> #method) protocolName equals: self extensionProtocolName
]

{ #category : 'tests' }
ChanelProtocolOfOverridesCleanerTest >> testDoesNotUpdateIfOverriddenMethodDeprecatesItself [

	class compile: 'method self deprecated: ''Use another one''. ^ 1' classified: 'accessing'.
	subclass compile: 'method ^ 2' classified: 'random'.

	self runCleaner.

	self assert: (subclass >> #method) protocolName equals: 'random'
]

{ #category : 'tests' }
ChanelProtocolOfOverridesCleanerTest >> testDoesNotUpdateIfOverriddenMethodIsAnExtension [

	class compile: 'method ^ 1' classified: self extensionProtocolName.
	subclass compile: 'method ^ 2' classified: 'random'.

	self runCleanerOn: {
			package.
			extensionPackage }.

	self assert: (subclass >> #method) protocolName equals: 'random'
]

{ #category : 'tests' }
ChanelProtocolOfOverridesCleanerTest >> testDoesNotUpdateIfOverriddenMethodIsDeprecated [

	class compile: 'method ^ 1' classified: 'accessing - deprecated'.
	subclass compile: 'method ^ 2' classified: 'random'.

	self runCleaner.

	self assert: (subclass >> #method) protocolName equals: 'random'
]

{ #category : 'tests' }
ChanelProtocolOfOverridesCleanerTest >> testDoesNotUpdateIfOverriddenMethodIsUnclassified [

	class compile: 'method ^ 1' classified: 'as yet unclassified'.
	subclass compile: 'method ^ 2' classified: 'random'.

	self runCleaner.

	self assert: (subclass >> #method) protocolName equals: 'random'
]

{ #category : 'tests' }
ChanelProtocolOfOverridesCleanerTest >> testDoesNotUpdateMethodWithoutOverriddenMethod [

	subclass compile: 'method ^ 1' classified: 'random'.

	self runCleaner.

	self assert: (subclass >> #method) protocolName equals: 'random'
]

{ #category : 'tests' }
ChanelProtocolOfOverridesCleanerTest >> testDoesNotUpdateTestMethod [

	| testClass testSubclass |
	testClass := self createTestCaseNamed: #ChanelProtocolOfOverridesCleanerTestFakeTest.
	testSubclass := self createSubclassOf: testClass named: #ChanelProtocolOfOverridesCleanerTestFakeSubTest.
	testClass compile: 'testMethod' classified: 'tests'.
	testSubclass compile: 'testMethod' classified: 'tests - special'.

	self runCleaner.

	self assert: (testSubclass >> #testMethod) protocolName equals: 'tests - special'
]

{ #category : 'tests' }
ChanelProtocolOfOverridesCleanerTest >> testOverrideTakesTheProtocolOfAMethodOutsideOfTheCleanedPackages [

	class compile: 'printOn: aStream' classified: 'random'.

	self runCleaner.

	self assert: (class >> #printOn:) protocolName equals: 'printing'
]

{ #category : 'tests' }
ChanelProtocolOfOverridesCleanerTest >> testOverrideTakesTheProtocolOfTheOverriddenMethod [

	class compile: 'method ^ 1' classified: 'accessing'.
	subclass compile: 'method ^ 2' classified: 'random'.

	self runCleaner.

	self assert: (class >> #method) protocolName equals: 'accessing'.
	self assert: (subclass >> #method) protocolName equals: 'accessing'
]

{ #category : 'tests' }
ChanelProtocolOfOverridesCleanerTest >> testOverrideTakesTheProtocolOfTheOverriddenMethodInAllTheHierarchy [

	| subSubclass |
	subSubclass := self createSubclassOf: subclass named: #ChanelProtocolOfOverridesCleanerTestFakeSubSubclass.
	class compile: 'method ^ 1' classified: 'accessing'.
	subclass compile: 'method ^ 2' classified: 'random'.
	subSubclass compile: 'method ^ 3' classified: 'other'.

	self runCleaner.

	self assert: (subclass >> #method) protocolName equals: 'accessing'.
	self assert: (subSubclass >> #method) protocolName equals: 'accessing'
]

{ #category : 'tests' }
ChanelProtocolOfOverridesCleanerTest >> testOverrideTakesTheProtocolOfTheOverriddenMethodOnClassSide [

	class class compile: 'method ^ 1' classified: 'accessing'.
	subclass class compile: 'method ^ 2' classified: 'random'.

	self runCleaner.

	self assert: (subclass class >> #method) protocolName equals: 'accessing'
]
