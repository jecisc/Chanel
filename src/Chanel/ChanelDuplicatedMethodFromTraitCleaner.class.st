"
Description
--------------------

If methods present on traits are duplicated on classes, I remove the duplicated version.
"
Class {
	#name : 'ChanelDuplicatedMethodFromTraitCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel',
	#package : 'Chanel'
}

{ #category : 'cleaning' }
ChanelDuplicatedMethodFromTraitCleaner >> clean [

	self configuration localMethods
		select: [ :method | self isDuplicatedFromTrait: method ]
		thenDo: #removeMethod
]

{ #category : 'testing' }
ChanelDuplicatedMethodFromTraitCleaner >> isDuplicatedFromTrait: aMethod [

	| class composition |
	class := aMethod methodClass instanceSide.
	class hasTraitComposition ifFalse: [ ^ false ].
	composition := aMethod isInstanceSide
		               ifTrue: [ class traitComposition ]
		               ifFalse: [ class traitComposition classComposition ].
	^ (composition compiledMethodAt: aMethod selector ifAbsent: [ ^ false ]) ast = aMethod ast
]
