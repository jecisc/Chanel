"
Description
--------------------

I am a cleaner trying to extract assignations from conditions.
"
Class {
	#name : 'ChanelExtractAssignationsFromConditionals',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelExtractAssignationsFromConditionals class >> group [

	^ #conditionals
]

{ #category : 'testing' }
ChanelExtractAssignationsFromConditionals >> canExtractAssignationFrom: aNode [

	^ aNode isMessage and: [
			  aNode isCascaded not and: [
					  aNode isConditionNecessarilyExecutingABranch and: [
						  (aNode arguments allSatisfy: [ :argument | argument isBlock and: [ argument lastStatementIsAssignment ] ]) and: [ (aNode arguments collect: #lastAssignmentVariable as: Set) size = 1 ] ] ] ]
]

{ #category : 'cleaning' }
ChanelExtractAssignationsFromConditionals >> clean [
  (self cleanASTs: (self configuration localMethods collect: #ast)) do: #install
]

{ #category : 'cleaning' }
ChanelExtractAssignationsFromConditionals >> cleanASTs: aCollectionOfASTs [
	"In the end we run again the cleaning on ASTs because we can have case of nested conditionals each of the having assignations in their branches."

	| updatedASTs |
	updatedASTs := IdentitySet new. "Two classes can have the same method, and their ASTs are equal."
	aCollectionOfASTs do: [ :ast |
			ast allChildren
				select: [ :node | self canExtractAssignationFrom: node ]
				thenDo: [ :node |
						node inlineAssignationFromArguments.
						updatedASTs add: node methodNode ] ].
	updatedASTs ifNotEmpty: [ self cleanASTs: updatedASTs ].
	^ updatedASTs
]
