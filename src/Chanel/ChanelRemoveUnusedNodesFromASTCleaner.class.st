"
Description
--------------------

I am a cleaner removing some useless nodes from methods asts.
"
Class {
	#name : 'ChanelRemoveUnusedNodesFromASTCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel',
	#package : 'Chanel'
}

{ #category : 'accessing' }
ChanelRemoveUnusedNodesFromASTCleaner class >> requirements [
	^ { ChanelUnreadTemporaryCleaner }
]

{ #category : 'cleaning' }
ChanelRemoveUnusedNodesFromASTCleaner >> clean [

	| updatedASTs |
	updatedASTs := Set new.
	self configuration localMethods do: [ :method |
			method ast allChildren
				select: [ :node | node canBeUselessNode and: [ node allParents allSatisfy: #canHaveUselessChildren ] ]
				thenDo: [ :node |
						node removeFromTree.
						updatedASTs add: node methodNode ] ].
	updatedASTs do: #install
]
