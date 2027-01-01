"
Description
--------------------

I remove each methods only doing a super call. Does not remove methods with pragmas.

I keep `initialize` on the class side, because Pharo sends it at load only to the classes that define it themselves.
"
Class {
	#name : 'ChanelMethodsOnlyCallingSuperCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelMethodsOnlyCallingSuperCleaner class >> group [

	^ #deadCode
]

{ #category : 'reporting' }
ChanelMethodsOnlyCallingSuperCleaner class >> reasonToCheck: aMethodChange in: aReport [

	^ self reasonToCheckRemoval: aMethodChange
]

{ #category : 'accessing' }
ChanelMethodsOnlyCallingSuperCleaner class >> requirements [

	^ {
		  ChanelRemoveUnusedNodesFromASTCleaner.
		  ChanelNilAssignationInInitializeCleaner.
		  ChanelRemoveAssigmentWithoutEffectCleaner.
		  ChanelReturnSelfCleaner }
]

{ #category : 'cleaning' }
ChanelMethodsOnlyCallingSuperCleaner >> clean [

	| matcher |
	matcher := ChanelAST parseTreeSearcherClass justSendsSuper.
	self configuration localMethods
		select: [ :method | (method hasPragma or: [ method isClassInitializer ]) not and: [ matcher executeMethod: method ast initialAnswer: false ] ]
		thenDo: #removeMethod
]
