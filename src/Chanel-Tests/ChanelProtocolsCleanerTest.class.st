"
A ChanelProtocolsCleanerTest is a test class for testing the behavior of ChanelProtocolsCleaner
"
Class {
	#name : 'ChanelProtocolsCleanerTest',
	#superclass : 'ChanelAbstractCleanerTest',
	#category : 'Chanel-Tests-Cleaners',
	#package : 'Chanel-Tests',
	#tag : 'Cleaners'
}

{ #category : 'running' }
ChanelProtocolsCleanerTest >> setUp [
	super setUp.
	class := self createDefaultClass
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testDisabledTestIsNotAHelper [

	class := self createDefaultTestClass.
	class compile: '_testMethod self fail' classified: 'tests'.

	self runCleaner.

	self assert: (class >> #_testMethod) protocolName equals: 'tests'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testDoesNotUpdateCloseProtocolIfAlreadyRight [
	class compile: 'method' classified: 'instance creation'.

	self runCleaner.

	self assert: (class >> #method) protocolName equals: 'instance creation'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testHelpersAreNotInProtocolOfTests [

	class := self createDefaultTestClass.
	#( 'tests' 'test' 'tests - layout' ) do: [ :protocol |
			class compile: 'helper: aNumber ^ aNumber' classified: protocol.

			self runCleaner.

			self assert: (class >> #helper:) protocolName equals: 'helpers' ]
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testHelpersAreNotUpdatedIfExtension [

	class := self createDefaultTestClass.
	class compile: 'helper ^ 1' classified: self extensionProtocolName.

	self runCleaner.

	self assert: (class >> #helper) protocolName equals: self extensionProtocolName
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testHelpersAreNotUpdatedIfNotInTestCase [

	class compile: 'helper ^ 1' classified: 'tests'.

	self runCleaner.

	self assert: (class >> #helper) protocolName equals: 'tests'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testHelpersAreNotUpdatedIfTheProtocolIsNotForTests [

	class := self createDefaultTestClass.
	#( 'testing' 'test data' 'tests - fixture' 'tests - helper' ) do: [ :protocol |
			class compile: 'helper ^ 1' classified: protocol.

			self runCleaner.

			self assert: (class >> #helper) protocolName equals: protocol ]
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testMethodInSpecificProtocol [
	class compile: 'initialize' classified: 'random'.

	self runCleaner.

	self assert: (class >> #initialize) protocolName equals: 'initialization'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testMethodInSpecificProtocolInTrait [
	| trait |
	trait := self createDefaultTrait.

	trait compile: 'initialize' classified: 'random'.

	self runCleaner.

	self assert: (trait >> #initialize) protocolName equals: 'initialization'.

	self deny: (class localSelectors includes: #initialize).
	self assert: (trait localSelectors includes: #initialize)
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testMethodInSpecificProtocolNotUpdateIfExtension [
	class compile: 'initialize' classified: self extensionProtocolName.

	self runCleaner.

	self assert: (class >> #initialize) protocolName equals: self extensionProtocolName
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testMethodInSpecificProtocolNotUpdateIfNotInTheList [
	class compile: 'initialize2' classified: 'random'.

	self runCleaner.

	self assert: (class >> #initialize2) protocolName equals: 'random'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testMethodInSpecificProtocolOnClassSide [

	class class compile: 'initialize' classified: 'random'.

	self runCleaner.

	self assert: (class class >> #initialize) protocolName equals: 'class initialization'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testMethodInSpecificProtocolOnClassSideIfAlreadyRight [

	class class compile: 'initialize' classified: 'class initialization'.

	self runCleaner.

	self assert: (class class >> #initialize) protocolName equals: 'class initialization'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testMethodInSpecificProtocolSharedByBothSides [

	class class compile: 'isAbstract' classified: 'random'.

	self runCleaner.

	self assert: (class class >> #isAbstract) protocolName equals: 'testing'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testResetInSpecificProtocolOnClassSide [

	class class compile: 'reset' classified: 'random'.

	self runCleaner.

	self assert: (class class >> #reset) protocolName equals: 'class initialization'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testResetNotUpdatedOnInstanceSide [

	class compile: 'reset' classified: 'random'.

	self runCleaner.

	self assert: (class >> #reset) protocolName equals: 'random'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testTestMethodInProtocolTestIsMovedToTests [

	class := self createDefaultTestClass.
	class compile: 'testMethod' classified: 'test'.

	self runCleaner.

	self assert: (class >> #testMethod) protocolName equals: 'tests'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testTestMethodInSpecificProtocol [
	class := self createDefaultTestClass.
	class compile: 'setUp' classified: 'random'.

	self runCleaner.

	self assert: (class >> #setUp) protocolName equals: 'running'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testTestMethodInSpecificProtocolNotUpdatedIfExtension [
	class := self createDefaultTestClass.
	class compile: 'setUp' classified: self extensionProtocolName.

	self runCleaner.

	self assert: (class >> #setUp) protocolName equals: self extensionProtocolName
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testTestMethodInSpecificProtocolNotUpdatedIfNotInTestCase [
	class compile: 'setUp' classified: 'random'.

	self runCleaner.

	self assert: (class >> #setUp) protocolName equals: 'random'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testTestMethodInSpecificProtocolNotUpdatedIfNotInTheList [
	class := self createDefaultTestClass.
	class compile: 'toto' classified: 'random'.

	self runCleaner.

	self assert: (class >> #toto) protocolName equals: 'random'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testTestMethodInSpecificProtocolNotUpdatedInTrait [
	| trait |
	trait := self createDefaultTrait.
	class := self createDefaultTestClass.

	class setTraitComposition: trait.

	trait compile: 'setUp' classified: 'random'.

	self runCleaner.

	self assert: (trait >> #setUp) protocolName equals: 'random'.

	self deny: (class localSelectors includes: #setUp).
	self assert: (trait localSelectors includes: #setUp)
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testTestMethodsAreInRightProtocol [
	class := self createDefaultTestClass.
	class compile: 'testMethod' classified: 'not a test'.

	self runCleaner.

	self assert: (class >> #testMethod) protocolName equals: 'tests'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testTestMethodsProtocolAreNotUpdateIfExtension [
	class := self createDefaultTestClass.
	class compile: 'testMethod' classified: self extensionProtocolName.

	self runCleaner.

	self assert: (class >> #testMethod) protocolName equals: self extensionProtocolName
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testTestMethodsProtocolAreNotUpdateIfNotInTestCase [
	class compile: 'testMethod' classified: 'not a test'.

	self runCleaner.

	self assert: (class >> #testMethod) protocolName equals: 'not a test'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testTestMethodsProtocolAreNotUpdateIfStartingByTest [
	class := self createDefaultTestClass.
	class compile: 'testMethod' classified: 'test - protocols'.

	self runCleaner.

	self assert: (class >> #testMethod) protocolName equals: 'test - protocols'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testUpdateCloseProtocol [
	class compile: 'method' classified: 'instance-creation'.

	self runCleaner.

	self assert: (class >> #method) protocolName equals: 'instance creation'
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testUpdateCloseProtocolInTrait [
	| trait |
	trait := self createDefaultTrait.

	class setTraitComposition: trait.

	trait compile: 'method' classified: 'instance-creation'.

	self runCleaner.

	self assert: (trait >> #method) protocolName equals: 'instance creation'.

	self deny: (class localSelectors includes: #method ).
	self assert: (trait localSelectors includes: #method)
]

{ #category : 'tests' }
ChanelProtocolsCleanerTest >> testUpdateCloseProtocolOnClassSide [
	class class compile: 'method' classified: 'instance-creation'.

	self runCleaner.

	self assert: (class class>> #method) protocolName equals: 'instance creation'
]
