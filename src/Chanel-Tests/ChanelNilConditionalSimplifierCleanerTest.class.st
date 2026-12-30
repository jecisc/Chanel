"
A ChanelNilConditionalSimplifierCleanerTest is a test class for testing the behavior of ChanelNilConditionalSimplifierCleaner
"
Class {
	#name : 'ChanelNilConditionalSimplifierCleanerTest',
	#superclass : 'ChanelMethodRewriterCleanerTest',
	#category : 'Chanel-Tests-Cleaners',
	#package : 'Chanel-Tests',
	#tag : 'Cleaners'
}

{ #category : 'helpers' }
ChanelNilConditionalSimplifierCleanerTest >> expressionWithNoReplacement [
	^ '10 ifNotNil: [ false ]'
]

{ #category : 'helpers' }
ChanelNilConditionalSimplifierCleanerTest >> replacementPair [
	^ '10 isNil ifFalse: [ false ]' -> '10 ifNotNil: [ false ]'
]

{ #category : 'running' }
ChanelNilConditionalSimplifierCleanerTest >> setUp [
	super setUp.
	class := self createDefaultClass
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testDoesNotReplaceIfItIntroduceAnInfinitLoop [
	| oldMethod |
	class
		compile:
			'ifNotNil: aBlock
  ^self isNil ifFalse: aBlock'.

	oldMethod := class >> #ifNotNil:.

	self runCleaner.

	self
		assert: (class >> #ifNotNil:) sourceCode
		equals:
			'ifNotNil: aBlock
  ^self isNil ifFalse: aBlock'.

	self assert: class >> #ifNotNil: identicalTo: oldMethod
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testDoesNotReplaceIfItIntroduceAnInfinitLoop2 [
	| oldMethod |
	class
		compile:
			'ifNotNil: aBlock
  self isNil ifFalse: aBlock'.

	oldMethod := class >> #ifNotNil:.

	self runCleaner.

	self
		assert: (class >> #ifNotNil:) sourceCode
		equals:
			'ifNotNil: aBlock
  self isNil ifFalse: aBlock'.

	self assert: class >> #ifNotNil: identicalTo: oldMethod
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testDoesNotReplaceIfValueIsAnArgument [

	self denyIsRewritten: 'self assert: (10 isNil ifTrue: [ false ])'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testDoesNotReplaceIfValueIsReturned [

	self denyIsRewritten: '^ 10 isNil ifTrue: [ false ]'.
	self denyIsRewritten: '^ 10 isNotNil ifFalse: [ false ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testDoesNotReplaceIfValueIsTheResultOfABlock [

	self denyIsRewritten: '#() collect: [ :element | element isNil ifTrue: [ 2 ] ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testIsNilIfFalse [
	self assert: '10 isNil ifFalse: [ false ]' isRewrittenAs: '10 ifNotNil: [ false ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testIsNilIfFalseIfTrue [
	self assert: '10 isNil ifFalse: [ false ] ifTrue: [ true ]' isRewrittenAs: '10 ifNil: [ true ] ifNotNil: [ false ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testIsNilIfTrue [
	self assert: '10 isNil ifTrue: [ false ]' isRewrittenAs: '10 ifNil: [ false ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testIsNilIfTrueIfFalse [
	self assert: '10 isNil ifTrue: [ false ] ifFalse: [ true ]' isRewrittenAs: '10 ifNil: [ false ] ifNotNil: [ true ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testIsNotNilIfFalse [
	self assert: '10 isNotNil ifFalse: [ false ]' isRewrittenAs: '10 ifNil: [ false ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testIsNotNilIfFalseIfTrue [
	self assert: '10 isNotNil ifFalse: [ false ] ifTrue: [ true ]' isRewrittenAs: '10 ifNil: [ false ] ifNotNil: [ true ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testIsNotNilIfTrue [
	self assert: '10 isNotNil ifTrue: [ false ]' isRewrittenAs: '10 ifNotNil: [ false ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testIsNotNilIfTrueIfFalse [
	self assert: '10 isNotNil ifTrue: [ false ] ifFalse: [ true ]' isRewrittenAs: '10 ifNil: [ true ] ifNotNil: [ false ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testReplaceByIfNotNilIfValueIsReturned [

	self assert: '^10 isNil ifFalse: [ false ]' isRewrittenAs: '^10 ifNotNil: [ false ]'.
	self assert: '^10 isNotNil ifTrue: [ false ]' isRewrittenAs: '^10 ifNotNil: [ false ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testReplaceInBranchOfConditional [

	self assert: 'true ifTrue: [ 10 isNil ifTrue: [ false ] ]' isRewrittenAs: 'true ifTrue: [ 10 ifNil: [ false ] ]'
]

{ #category : 'tests' }
ChanelNilConditionalSimplifierCleanerTest >> testReplaceTwoBranchesIfValueIsReturned [

	self assert: '^10 isNil ifTrue: [ false ] ifFalse: [ true ]' isRewrittenAs: '^10 ifNil: [ false ] ifNotNil: [ true ]'
]
