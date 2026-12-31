"
Description
--------------------

I am a cleaner removing some useless nodes from methods asts.
"
Class {
	#name : 'ChanelRemoveUnusedNodesFromASTCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelRemoveUnusedNodesFromASTCleaner class >> group [

	^ #deadCode
]

{ #category : 'reporting' }
ChanelRemoveUnusedNodesFromASTCleaner class >> reasonToCheck: aMethodChange in: aReport [

	^ 'the node can be a tag, or its evaluation can have an effect'
]

{ #category : 'accessing' }
ChanelRemoveUnusedNodesFromASTCleaner class >> requirements [
	^ { ChanelUnreadTemporaryCleaner }
]

{ #category : 'cleaning' }
ChanelRemoveUnusedNodesFromASTCleaner >> clean [

	| updatedASTs |
	updatedASTs := IdentitySet new. "Two classes can have the same method, and their ASTs are equal."
	self configuration localMethods do: [ :method |
			(self uselessStatementsOf: method) do: [ :node |
					node removeFromTree.
					updatedASTs add: node methodNode ] ].
	updatedASTs do: #install
]

{ #category : 'accessing' }
ChanelRemoveUnusedNodesFromASTCleaner >> uselessStatementsOf: aMethod [
	"I look only at the statements, because the arguments of a block are also nodes that nobody uses, but they are declarations."

	^ aMethod ast allChildren select: [ :node | node canBeUselessNode and: [ node parent isSequence and: [ node allParents allSatisfy: #canHaveUselessChildren ] ] ]
]
