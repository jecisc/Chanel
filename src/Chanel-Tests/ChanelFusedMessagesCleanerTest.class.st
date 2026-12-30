Class {
	#name : 'ChanelFusedMessagesCleanerTest',
	#superclass : 'ChanelMethodRewriterCleanerTest',
	#category : 'Chanel-Tests-Cleaners',
	#package : 'Chanel-Tests',
	#tag : 'Cleaners'
}

{ #category : 'helpers' }
ChanelFusedMessagesCleanerTest >> expressionWithNoReplacement [

	^ 'self items count: #isActive'
]

{ #category : 'helpers' }
ChanelFusedMessagesCleanerTest >> replacementPair [

	^ '(self items select: #isActive) size' -> 'self items count: #isActive'
]

{ #category : 'running' }
ChanelFusedMessagesCleanerTest >> setUp [

	super setUp.
	class := self createDefaultClass
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testCollectAsSet [

	self assert: '(self items collect: #name) asSet' isRewrittenAs: 'self items collect: #name as: Set'
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testDetectIsNil [

	self assert: '(self items detect: #isActive ifNone: [ nil ]) isNil' isRewrittenAs: 'self items noneSatisfy: #isActive'
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testDetectIsNotNil [

	self assert: '(self items detect: #isActive ifNone: [ nil ]) isNotNil' isRewrittenAs: 'self items anySatisfy: #isActive'
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testDoesNotReplaceCascade [
	"The other messages of the cascade would get another receiver."

	self denyIsRewritten: '(self items select: #isActive) size; yourself'
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testDoesNotReplaceCollectAsArray [
	"A set removes the duplicates in #collect: but not in #collect:as:."

	self denyIsRewritten: '(self items collect: [ :item | item name ]) asArray'
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testDoesNotReplaceDetectWithOtherDefaultValue [

	self denyIsRewritten: '(self items detect: [ :item | item isActive ] ifNone: [ self defaultItem ]) isNil'
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testDoesNotReplaceInTheMethodItWouldCall [
	"The method would call itself forever."

	| oldMethod |
	class compile: 'count: aBlock ^ (self select: aBlock) size' classified: 'enumerating'.
	oldMethod := class >> #count:.

	self runCleaner.

	self assert: class >> #count: identicalTo: oldMethod
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testDoesNotReplaceMessageToSuper [
	"#count: of the superclass can use a method that the class overrides."

	self denyIsRewritten: '(super select: [ :item | item isActive ]) size'
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testDoesNotReplaceSelectDo [
	"#select:thenDo: would change the collection during its iteration."

	self denyIsRewritten: '(self items select: [ :item | item isActive ]) do: [ :item | self items remove: item ]'
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testFusedMessageInABlockOfAFusedMessage [

	class compile: 'toClean ^ (self items select: [ :item | (item children select: #isActive) size > 1 ]) size' classified: 'accessing'.

	self runCleaner.

	self deny: ((class >> #toClean) sourceCode includesSubstring: 'select:').
	self deny: ((class >> #toClean) sourceCode includesSubstring: 'size')
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testFusedMessageInAnArgument [

	self assert: '10 + (self items select: #isActive) size' isRewrittenAs: '10 + (self items count: #isActive)'
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testNestedFusedMessages [

	self assert: '((self items collect: #name) asSet select: #isActive) size' isRewrittenAs: '(self items collect: #name as: Set) count: #isActive'
]

{ #category : 'tests' }
ChanelFusedMessagesCleanerTest >> testSelectSize [

	self assert: '(self items select: #isActive) size' isRewrittenAs: 'self items count: #isActive'
]
