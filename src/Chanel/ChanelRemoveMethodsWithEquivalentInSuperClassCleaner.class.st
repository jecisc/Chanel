"
Description
--------------------

I am a cleaner removing methods overriding another method with exactly the same AST.

I keep the methods sending a message to super, because the behavior changes if they are executed only once.

I keep `initialize` on the class side, because Pharo sends it at load only to the classes that define it themselves.

I keep `=` and `hash` when the other one is redefined, because they must be redefined together.
"
Class {
	#name : 'ChanelRemoveMethodsWithEquivalentInSuperClassCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleaner class >> group [

	^ #deadCode
]

{ #category : 'reporting' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleaner class >> reasonToCheck: aMethodChange in: aReport [

	^ self reasonToCheckRemoval: aMethodChange
]

{ #category : 'accessing' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleaner class >> requirements [

	^ {
		  ChanelRemoveUnusedNodesFromASTCleaner.
		  ChanelNilAssignationInInitializeCleaner.
		  ChanelRemoveAssigmentWithoutEffectCleaner.
		  ChanelReturnSelfCleaner }
]

{ #category : 'cleaning' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleaner >> clean [

	self configuration localMethods
		select: [ :method | (method methodClass instanceSide isTrait or: [ method isClassInitializer ]) not and: [ self hasEquivalentInSuperClass: method ] ]
		thenDo: #removeMethod
]

{ #category : 'testing' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleaner >> hasEquivalentInSuperClass: aMethod [
	"A super send does not start its lookup at the same class in the two methods, so a method with one has no equivalent."

	| overridenMethod |
	aMethod methodClass superclass ifNil: [ ^ false ].
	overridenMethod := (aMethod methodClass superclass lookupSelector: aMethod selector) ifNil: [ ^ false ].
	(self isPairOf: aMethod redefinedSince: overridenMethod methodClass) ifTrue: [ ^ false ].
	^ aMethod ast = overridenMethod ast and: [ aMethod sendNodes noneSatisfy: #isSuperSend ]
]

{ #category : 'testing' }
ChanelRemoveMethodsWithEquivalentInSuperClassCleaner >> isPairOf: aMethod redefinedSince: aClass [
	"`=` and `hash` must be redefined together. Return true if the method is one of them and if the other one is not the same in the class of the method and in the superclass that I receive."

	| pairSelector pairMethod |
	(#( #= #hash ) includes: aMethod selector) ifFalse: [ ^ false ].
	pairSelector := aMethod selector = #hash
		                ifTrue: [ #= ]
		                ifFalse: [ #hash ].
	pairMethod := (aMethod methodClass lookupSelector: pairSelector) ifNil: [ ^ false ].
	^ (aClass lookupSelector: pairSelector)
		  ifNil: [ true ]
		  ifNotNil: [ :inheritedMethod | pairMethod ast ~= inheritedMethod ast ]
]
