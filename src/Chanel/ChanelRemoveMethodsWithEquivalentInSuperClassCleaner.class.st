"
Description
--------------------

I am a cleaner removing methods overriding another method with exactly the same AST.

I keep the methods sending a message to super, because the behavior changes if they are executed only once.

I keep `initialize` on the class side, because Pharo sends it at load only to the classes that define it themselves.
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
	^ aMethod ast = overridenMethod ast and: [ aMethod sendNodes noneSatisfy: #isSuperSend ]
]
