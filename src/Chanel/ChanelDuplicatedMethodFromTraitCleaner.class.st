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

	self configuration definedClasses
		select: #hasTraitComposition
		thenDo: #removeDuplicatedMethodsFromTrait
]
