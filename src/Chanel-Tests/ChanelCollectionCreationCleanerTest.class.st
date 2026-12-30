"
A ChanelCollectionCreationCleanerTest is a test class for testing the behavior of ChanelCollectionCreationCleaner
"
Class {
	#name : 'ChanelCollectionCreationCleanerTest',
	#superclass : 'ChanelMethodRewriterCleanerTest',
	#category : 'Chanel-Tests-Cleaners',
	#package : 'Chanel-Tests',
	#tag : 'Cleaners'
}

{ #category : 'helpers' }
ChanelCollectionCreationCleanerTest >> expressionWithNoReplacement [

	^ 'Set withAll: self items'
]

{ #category : 'helpers' }
ChanelCollectionCreationCleanerTest >> replacementPair [

	^ 'Set new addAll: self items; yourself' -> 'Set withAll: self items'
]

{ #category : 'running' }
ChanelCollectionCreationCleanerTest >> setUp [

	super setUp.
	class := self createDefaultClass
]

{ #category : 'tests' }
ChanelCollectionCreationCleanerTest >> testAdd [

	#( 'Set' 'IdentitySet' 'OrderedCollection' 'Bag' ) do: [ :name | self assert: name , ' new add: self item; yourself' isRewrittenAs: name , ' with: self item' ]
]

{ #category : 'tests' }
ChanelCollectionCreationCleanerTest >> testAddAll [

	#( 'Set' 'IdentitySet' 'OrderedCollection' 'Bag' ) do: [ :name | self assert: name , ' new addAll: self items; yourself' isRewrittenAs: name , ' withAll: self items' ]
]

{ #category : 'tests' }
ChanelCollectionCreationCleanerTest >> testDoesNotReplaceOtherClasses [
	"The other classes can have another #new, or not understand the new message."

	self
		denyIsRewritten: 'self collectionClass new addAll: self items; yourself';
		denyIsRewritten: 'WriteStream new addAll: self items; yourself'
]

{ #category : 'tests' }
ChanelCollectionCreationCleanerTest >> testDoesNotReplaceSeveralAdditions [

	self
		denyIsRewritten: 'Set new add: self item; add: self otherItem; yourself';
		denyIsRewritten: 'Set new addAll: self items; add: self item; yourself'
]

{ #category : 'tests' }
ChanelCollectionCreationCleanerTest >> testDoesNotReplaceWithoutYourself [
	"Without #yourself, the expression returns the argument and not the collection."

	self
		denyIsRewritten: '^ Set new addAll: self items';
		denyIsRewritten: '^ Set new add: self item'
]

{ #category : 'tests' }
ChanelCollectionCreationCleanerTest >> testReplaceNested [

	self assert: 'Set new addAll: (OrderedCollection new add: self item; yourself); yourself' isRewrittenAs: 'Set withAll: (OrderedCollection with: self item)'
]

{ #category : 'tests' }
ChanelCollectionCreationCleanerTest >> testReplacementsAreEquivalent [

	{
		Set.
		IdentitySet.
		OrderedCollection.
		Bag } do: [ :collectionClass |
			{
				#(  ).
				#( 1 2 2 ).
				'text'.
				(1 to: 100).
				{ (1 -> 2) } asDictionary.
				#( nil ) } do: [ :items |
					self assert: (collectionClass withAll: items) equals: (collectionClass new
							 addAll: items;
							 yourself).
					self assert: (collectionClass with: items) equals: (collectionClass new
							 add: items;
							 yourself) ] ]
]
