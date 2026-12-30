"
Description
--------------------

If methods present on traits are duplicated on classes, I remove the duplicated version.
"
Class {
	#name : 'ChanelDuplicatedMethodFromTraitCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelDuplicatedMethodFromTraitCleaner class >> group [

	^ #deadCode
]

{ #category : 'reporting' }
ChanelDuplicatedMethodFromTraitCleaner class >> reasonToCheck: aMethodChange in: aReport [

	^ self reasonToCheckRemoval: aMethodChange
]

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
