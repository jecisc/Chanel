"
A ChanelExistsConditionalSimplifierCleanerTest is a test class for testing the behavior of ChanelExistsConditionalSimplifierCleaner
"
Class {
	#name : 'ChanelExistsConditionalSimplifierCleanerTest',
	#superclass : 'ChanelMethodRewriterCleanerTest',
	#category : 'Chanel-Tests-Cleaners',
	#package : 'Chanel-Tests',
	#tag : 'Cleaners'
}

{ #category : 'helpers' }
ChanelExistsConditionalSimplifierCleanerTest >> expressionWithNoReplacement [

	^ 'self file ifExists: [ 1 ]'
]

{ #category : 'helpers' }
ChanelExistsConditionalSimplifierCleanerTest >> replacementPair [

	^ 'self file exists ifTrue: [ 1 ]' -> 'self file ifExists: [ 1 ]'
]

{ #category : 'running' }
ChanelExistsConditionalSimplifierCleanerTest >> setUp [

	super setUp.
	class := self createDefaultClass
]

{ #category : 'tests' }
ChanelExistsConditionalSimplifierCleanerTest >> testDoesNotReplaceOneBranchWhenTheValueIsUsed [
	"When the branch is not executed, #ifTrue: returns nil but #ifExists: returns the file."

	self
		denyIsRewritten: '^ self file exists ifTrue: [ 1 ]';
		denyIsRewritten: '^ self file exists ifFalse: [ 1 ]';
		denyIsRewritten: 'self foo: (self file exists ifTrue: [ 1 ])'
]

{ #category : 'tests' }
ChanelExistsConditionalSimplifierCleanerTest >> testDoesNotReplaceOtherArguments [
	"The files send #cull: to the argument, so it has to be a block."

	self
		denyIsRewritten: '^ self file exists ifTrue: 1 ifFalse: 2';
		denyIsRewritten: 'self file exists ifTrue: self action'
]

{ #category : 'tests' }
ChanelExistsConditionalSimplifierCleanerTest >> testIfAbsent [

	self assert: 'self file exists ifFalse: [ 1 ]' isRewrittenAs: 'self file ifAbsent: [ 1 ]'
]

{ #category : 'tests' }
ChanelExistsConditionalSimplifierCleanerTest >> testIfExists [

	self assert: 'self file exists ifTrue: [ 1 ]' isRewrittenAs: 'self file ifExists: [ 1 ]'
]

{ #category : 'tests' }
ChanelExistsConditionalSimplifierCleanerTest >> testIfExistsIfAbsent [

	self
		assert: '^ self file exists ifTrue: [ 1 ] ifFalse: [ 2 ]' isRewrittenAs: '^self file ifExists: [ 1 ] ifAbsent: [ 2 ]';
		assert: '^ self file exists ifFalse: [ 1 ] ifTrue: [ 2 ]' isRewrittenAs: '^self file ifExists: [ 2 ] ifAbsent: [ 1 ]'
]

{ #category : 'tests' }
ChanelExistsConditionalSimplifierCleanerTest >> testReplacementsAreEquivalent [

	<ignoreChanelCleaners: #( ChanelExistsConditionalSimplifierCleaner )>
	{
		FileLocator temp.
		(FileLocator temp / UUID new asString) } do: [ :file |
			self
				assert: (file
						 ifExists: [ 1 ]
						 ifAbsent: [ 2 ])
				equals: (file exists
						 ifTrue: [ 1 ]
						 ifFalse: [ 2 ]) ]
]
