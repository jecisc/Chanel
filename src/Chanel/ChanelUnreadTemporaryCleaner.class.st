"
Description
--------------------

I remove all temporaries that are defined but not read.
"
Class {
	#name : 'ChanelUnreadTemporaryCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelUnreadTemporaryCleaner class >> group [

	^ #deadCode
]

{ #category : 'reporting' }
ChanelUnreadTemporaryCleaner class >> reasonToCheck: aMethodChange in: aReport [

	^ aMethodChange oldState methodClass instanceSide isTestCase
		  ifTrue: [ 'the temporary can be there on purpose in a test' ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
ChanelUnreadTemporaryCleaner class >> requirements [
	^ { ChanelCutConditionalBranchesCleaner . ChanelNilAssignationInInitializeCleaner . ChanelRemoveAssigmentWithoutEffectCleaner }
]

{ #category : 'cleaning' }
ChanelUnreadTemporaryCleaner >> clean [
	self configuration localMethods
		do: [ :method |
			(method ast allTemporaries select: #isNotReadOnce)
				ifNotEmpty: [ :temporariesToRemove |
					temporariesToRemove do: #inlineTemporary.
					method installAST ] ]
]
