"
Description
--------------------

I am a cleaner trying to extract returns from conditions.
"
Class {
	#name : 'ChanelExtractReturnFromAllBranchesCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelExtractReturnFromAllBranchesCleaner class >> group [

	^ #conditionals
]

{ #category : 'testing' }
ChanelExtractReturnFromAllBranchesCleaner >> canExtractReturnFrom: aNode [

	^ aNode isMessage and: [
			  aNode isCascaded not and: [
				  (aNode parent isLast: aNode) and: [ aNode isConditionNecessarilyExecutingABranch and: [ aNode arguments allSatisfy: [ :argument | argument isBlock and: [ argument lastStatementIsReturn ] ] ] ] ] ]
]

{ #category : 'cleaning' }
ChanelExtractReturnFromAllBranchesCleaner >> clean [
  (self cleanASTs: (self configuration localMethods collect: #ast)) do: #install
]

{ #category : 'cleaning' }
ChanelExtractReturnFromAllBranchesCleaner >> cleanASTs: aCollectionOfASTs [
	"In the end we run again the cleaning on ASTs because we can have case of nested conditionals each of the having returns in their branches."

	| updatedASTs |
	updatedASTs := IdentitySet new. "Two classes can have the same method, and their ASTs are equal."
	aCollectionOfASTs do: [ :ast |
			ast allChildren
				select: [ :node | self canExtractReturnFrom: node ]
				thenDo: [ :node |
						node arguments do: #inlineLastStatement.
						node wrapsInReturn.
						updatedASTs add: node methodNode ] ].
	updatedASTs ifNotEmpty: [ self cleanASTs: updatedASTs ].
	^ updatedASTs
]
