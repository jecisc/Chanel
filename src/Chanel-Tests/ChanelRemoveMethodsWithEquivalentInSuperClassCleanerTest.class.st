"
A ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest is a test class for testing the behavior of ChanelRemoveMethodsWithEquivalentInSuperClassCleaner
"
Class {
	#name : 'ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest',
	#superclass : 'ChanelAbstractCleanerTest',
	#instVars : [
		'superClass'
	],
	#category : 'Chanel-Tests-Cleaners',
	#package : 'Chanel-Tests',
	#tag : 'Cleaners'
}

{ #category : 'running' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> setUp [
	super setUp.
	superClass := self createDefaultClass.
	class := self createSubclassOf: superClass named: #ChanelRemoveMethodssWithSuperEquavalentSubClassFake
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testClassRemoveMethodWithEquivalentInSuperClass [
	superClass class compile: 'methodTest
	^2'.

	class class compile: 'methodTest
	^2'.

	self runCleaner.

	self assert: (superClass class localSelectors includes: #methodTest).
	self deny: (class class localSelectors includes: #methodTest)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testDoesNotRemoveEqualityOfAClassThatRedefinesHash [

	superClass compile: '= anObject ^ self name = anObject name'.
	class
		compile: '= anObject ^ self name = anObject name';
		compile: 'hash ^ 2'.

	self runCleaner.

	self assert: (class localSelectors includes: #=)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testDoesNotRemoveExtensionOfOtherPackage [

	superClass compile: 'method
	^2'.

	class
		compile: 'method
	^2'
		classified: self extensionProtocolName.

	self runCleaner.

	self assert: (class localSelectors includes: #method)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testDoesNotRemoveHashOfAClassThatRedefinesEquality [

	superClass compile: 'hash ^ 2'.
	class
		compile: '= anObject ^ self name = anObject name';
		compile: 'hash ^ 2'.

	self runCleaner.

	self assert: (class localSelectors includes: #hash)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testDoesNotRemoveInitializeOnClassSide [

	superClass class compile: 'initialize
	self name'.
	class class compile: 'initialize
	self name'.

	self runCleaner.

	self assert: (class class localSelectors includes: #initialize)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testDoesNotRemoveMethodIfNotPresentInSuperClass [
	class compile: 'method
	^3'.

	self runCleaner.

	self deny: (superClass localSelectors includes: #method).
	self assert: (class localSelectors includes: #method)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testDoesNotRemoveMethodSendingSuper [

	superClass compile: 'method
	^super hash'.

	class compile: 'method
	^super hash'.

	self runCleaner.

	self assert: (superClass localSelectors includes: #method).
	self assert: (class localSelectors includes: #method)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testDoesNotRemoveMethodSendingSuperInBlock [

	superClass compile: 'method
	^[ super hash ]'.

	class compile: 'method
	^[ super hash ]'.

	self runCleaner.

	self assert: (superClass localSelectors includes: #method).
	self assert: (class localSelectors includes: #method)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testDoesNotRemoveMethodsFromTrait [
	| trait |
	trait := self createDefaultTrait.

	class setTraitComposition: trait.

	superClass compile: 'method
	^2'.

	trait compile: 'method
	^3'.

	self runCleaner.

	self assert: (superClass localSelectors includes: #method).
	self deny: (class localSelectors includes: #method).
	self assert: (trait localSelectors includes: #method)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testDoesNotRemoveNotEquivalentMethod [
	superClass compile: 'method
	^2'.

	class compile: 'method
	^3'.

	self runCleaner.

	self assert: (superClass localSelectors includes: #method).
	self assert: (class localSelectors includes: #method)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testDoesNotRemoveNotEquivalentMethodWithPragma [
	superClass compile: 'method
	^2'.

	class compile: 'method
	<pragma>
	^2'.

	self runCleaner.

	self assert: (superClass localSelectors includes: #method).
	self assert: (class localSelectors includes: #method)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testRemoveEqualityAndHashWithEquivalentsInSuperClass [

	{
		superClass.
		class } do: [ :aClass |
			aClass
				compile: '= anObject ^ self name = anObject name';
				compile: 'hash ^ 2' ].

	self runCleaner.

	self assertEmpty: class localSelectors
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testRemoveExtensionOfTheCleanedPackage [

	superClass compile: 'method
	^2'.

	class
		compile: 'method
	^2'
		classified: self extensionProtocolName.

	self runCleanerOn: { extensionPackage }.

	self assert: (superClass localSelectors includes: #method).
	self deny: (class localSelectors includes: #method)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testRemoveMethodWithEquivalentInSuperClass [
	superClass compile: 'method
	^2'.

	class compile: 'method
	^2'.

	self runCleaner.

	self assert: (superClass localSelectors includes: #method).
	self deny: (class localSelectors includes: #method)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testRemoveMethodWithEquivalentInSuperClassWithComment [
	superClass compile: 'method
	^2'.

	class compile: 'method
	"I don''t care about comments."
	^2'.

	self runCleaner.

	self assert: (superClass localSelectors includes: #method).
	self deny: (class localSelectors includes: #method)
]

{ #category : 'tests' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleanerTest >> testRemoveMethodWithEquivalentInSuperClassWithJustCommentDifference [
	superClass compile: 'method
	^2'.

	class compile: 'method
	"I don''t care about comments."
	^2'.

	self runCleaner.

	self assert: (superClass localSelectors includes: #method).
	self deny: (class localSelectors includes: #method)
]
