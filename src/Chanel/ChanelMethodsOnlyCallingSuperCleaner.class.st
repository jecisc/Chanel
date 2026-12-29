"
Description
--------------------

I remove each methods only doing a super call. Does not remove methods with pragmas.
"
Class {
	#name : 'ChanelMethodsOnlyCallingSuperCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel',
	#package : 'Chanel'
}

{ #category : 'accessing' }
ChanelMethodsOnlyCallingSuperCleaner class >> requirements [
	^ { ChanelRemoveUnusedNodesFromASTCleaner. ChanelNilAssignationInInitializeCleaner . ChanelRemoveAssigmentWithoutEffectCleaner }
]

{ #category : 'cleaning' }
ChanelMethodsOnlyCallingSuperCleaner >> clean [
	| matcher |
	matcher := ChanelAST parseTreeSearcherClass justSendsSuper.
	self configuration localMethods iterator
		| #hasPragma rejectIt
		| [ :method | matcher executeMethod: method ast initialAnswer: false ] selectIt
		> #removeMethod doIt
]
