"
Description
--------------------

I am a cleaner renaming each test case ending with ""Tests"" to end with ""Test"" since this is ""a XXTestCase"".
"
Class {
	#name : 'ChanelTestCaseNameCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'reporting' }
ChanelTestCaseNameCleaner class >> describe: aCleanerReport on: aStream [

	aCleanerReport removedClassNames do: [ :className |
			aStream << '	renamed ' << className << ': look for this name in strings and in the files of the repository'.
			aStream lf ]
]

{ #category : 'accessing' }
ChanelTestCaseNameCleaner class >> group [

	^ #tests
]

{ #category : 'cleaning' }
ChanelTestCaseNameCleaner >> clean [

	self configuration definedTestCases
		select: [ :class | (class name endsWith: 'Tests') and: [ (self class environment hasClassNamed: class name allButLast) not ] ]
		thenDo: [ :class | self rename: class as: class name allButLast ]
]

{ #category : 'cleaning' }
ChanelTestCaseNameCleaner >> rename: class as: aString [

	| refactoringClass parameter |
	('Renaming ' , class name , ' to ' , aString) record.
	self flag: #pharo10.
	self flag: #pharo11.
	parameter := SystemVersion current major < 10
		             ifTrue: [ class ]
		             ifFalse: [ class name ].
	refactoringClass := self class environment at: #RBRenameClassRefactoring ifAbsent: [ self class environment at: #ReRenameClassRefactoring ].
	(refactoringClass rename: parameter to: aString) execute
]
