"
Description
--------------------

I am a cleaner removing methods overriding another method with exactly the same AST.

I keep the methods sending a message to super, because the behavior changes if they are executed only once.
"
Class {
	#name : 'ChanelRemoveMethodsWithEquivalentInSuperClassCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel',
	#package : 'Chanel'
}

{ #category : 'accessing' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleaner class >> requirements [
	^ { ChanelRemoveUnusedNodesFromASTCleaner . ChanelNilAssignationInInitializeCleaner . ChanelRemoveAssigmentWithoutEffectCleaner }
]

{ #category : 'cleaning' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleaner >> clean [
	"A super send does not start its lookup at the same class in the two methods, so we keep the methods with one."

	| overridenMethod |
	self configuration definedClasses iterator | #isTrait rejectIt | [ :class | class localMethods , class class localMethods ] flatCollectIt | [ :method | method methodClass superclass isNil ] rejectIt
	| [ :method | (overridenMethod := method methodClass superclass lookupSelector: method selector) isNil ] rejectIt | [ :method | method ast = overridenMethod ast ] selectIt
	| [ :method | method sendNodes anySatisfy: #isSuperSend ] rejectIt > #removeMethod doIt
]
