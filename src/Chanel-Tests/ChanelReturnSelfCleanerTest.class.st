"
A ChanelReturnSelfCleanerTest is a test class for testing the behavior of ChanelReturnSelfCleaner
"
Class {
	#name : 'ChanelReturnSelfCleanerTest',
	#superclass : 'ChanelAbstractCleanerTest',
	#category : 'Chanel-Tests-Cleaners',
	#package : 'Chanel-Tests',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelReturnSelfCleanerTest >> fakeVariableNames [

	^ #( #test )
]

{ #category : 'running' }
ChanelReturnSelfCleanerTest >> setUp [

	super setUp.
	class := self createDefaultClass
]

{ #category : 'tests' }
ChanelReturnSelfCleanerTest >> testDoesNotRemoveOtherReturns [

	self
		denyIsRewritten: 'test := 1. ^ test';
		denyIsRewritten: 'test := 1. ^ self bar';
		denyIsRewritten: 'test := 1. ^ super bar'
]

{ #category : 'tests' }
ChanelReturnSelfCleanerTest >> testDoesNotRemoveReturnSelfInBlock [

	self
		denyIsRewritten: 'test ifNil: [ ^ self ]. test bar';
		denyIsRewritten: 'test ifNil: [ test bar. ^ self ]'
]

{ #category : 'tests' }
ChanelReturnSelfCleanerTest >> testDoesNotRemoveReturnSelfWhenABlockReturnsAnotherValue [
	"In this case, self is an answer of the method like the other one."

	self denyIsRewritten: 'test ifNotNil: [ ^ test ]. ^ self'
]

{ #category : 'tests' }
ChanelReturnSelfCleanerTest >> testDoesNotRemoveReturnSelfWhenItIsTheOnlyStatement [
	"The method would be empty, and look like a method to implement."

	self denyIsRewritten: '^ self'
]

{ #category : 'tests' }
ChanelReturnSelfCleanerTest >> testDoesNotRemoveReturnSelfWithComment [

	self denyIsRewritten: 'test := 1. ^ self "Because of a reason"'
]

{ #category : 'tests' }
ChanelReturnSelfCleanerTest >> testKeepCommentsOfOtherStatements [

	class compile: 'commented
	"Comment of the method"

	test := 1.
	"Comment of the end"
	^ self'.

	self runCleaner.

	self assert: ((class >> #commented) sourceCode includesSubstring: 'Comment of the method').
	self assert: ((class >> #commented) sourceCode includesSubstring: 'Comment of the end').
	self deny: ((class >> #commented) sourceCode includesSubstring: '^')
]

{ #category : 'tests' }
ChanelReturnSelfCleanerTest >> testRemoveReturnSelf [

	self assert: 'test := 1. ^ self' isRewrittenAs: 'test := 1'
]

{ #category : 'tests' }
ChanelReturnSelfCleanerTest >> testRemoveReturnSelfInSeveralClasses [

	self assert: 'test := 1. ^ self' isRewrittenInSeveralClassesAs: 'test := 1'
]

{ #category : 'tests' }
ChanelReturnSelfCleanerTest >> testRemoveReturnSelfInTrait [

	class := self createDefaultTrait.
	self assert: 'self bar. ^ self' isRewrittenAs: 'self bar'
]

{ #category : 'tests' }
ChanelReturnSelfCleanerTest >> testRemoveReturnSelfOnClassSide [

	class := class class.
	self assert: 'self bar. ^ self' isRewrittenAs: 'self bar'
]

{ #category : 'tests' }
ChanelReturnSelfCleanerTest >> testRemoveReturnSelfWhenABlockReturnsSelfToo [

	self assert: 'test ifNil: [ ^ self ]. test bar. ^ self' isRewrittenAs: 'test ifNil: [ ^self ].
  test bar'
]
