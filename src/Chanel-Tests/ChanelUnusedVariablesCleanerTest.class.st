Class {
	#name : 'ChanelUnusedVariablesCleanerTest',
	#superclass : 'ChanelAbstractCleanerTest',
	#category : 'Chanel-Tests-Cleaners',
	#package : 'Chanel-Tests',
	#tag : 'Cleaners'
}

{ #category : 'helpers' }
ChanelUnusedVariablesCleanerTest >> assertVariablesOf: aClass equals: aCollectionOfNames [

	self assert: (aClass slots collect: #name as: Array) equals: aCollectionOfNames
]

{ #category : 'accessing' }
ChanelUnusedVariablesCleanerTest >> fakeVariableNames [

	^ #( variable )
]

{ #category : 'running' }
ChanelUnusedVariablesCleanerTest >> setUp [

	super setUp.
	class := self createDefaultClass
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveClassInstanceVariableWithPragma [

	class class compile: 'initialize
	<ignoreUnusedVariables: #( variable )>'.

	self runCleaner.

	self assertVariablesOf: class class equals: #( variable ).
	self assertEmpty: class slots
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveSharedVariableOfASharedPool [

	class := (SharedPool << #ChanelFakePool)
		         sharedVariables: { #SharedVariable };
		         package: package name;
		         install.

	self runCleaner.

	self assert: (class hasClassVarNamed: #SharedVariable)
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveSharedVariableWithPragma [

	class addClassVarNamed: #SharedVariable.
	class addClassVarNamed: #OtherSharedVariable.
	class compile: 'initialize
	<ignoreUnusedClassVariables: #( SharedVariable )>
	super initialize'.

	self runCleaner.

	self assert: (class hasClassVarNamed: #SharedVariable).
	self deny: (class hasClassVarNamed: #OtherSharedVariable)
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveSpecialSlot [

	class := (Object << #ChanelFakeSpecialSlotClass)
		         slots: { (#variable => ObservableSlot) };
		         package: package name;
		         install.

	self runCleaner.

	self assertVariablesOf: class equals: #( variable )
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveUsedVariables [

	class addClassVarNamed: #SharedVariable.
	class compile: 'variable ^ variable'.
	class class compile: 'variable: anObject variable := anObject'.
	class class compile: 'sharedVariable ^ SharedVariable'.

	self runCleaner.

	self assertVariablesOf: class equals: #( variable ).
	self assertVariablesOf: class class equals: #( variable ).
	self assert: (class hasClassVarNamed: #SharedVariable)
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveVariableNamedInOtherPragma [

	class compile: 'foo
	<property: #variable>
	^ 1'.

	self runCleaner.

	self assertVariablesOf: class equals: #( variable )
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveVariableNamedInString [

	class compile: 'read: anObject ^ anObject instVarNamed: ''variable'''.

	self runCleaner.

	self assertVariablesOf: class equals: #( variable )
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveVariableNamedInSymbolOfAnArray [

	class compile: 'names ^ #( foo variable )'.

	self runCleaner.

	self assertVariablesOf: class equals: #( variable )
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveVariableOfATrait [

	| trait |
	trait := self createDefaultTrait.

	self runCleaner.

	self assertVariablesOf: trait equals: #( variable )
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveVariableUsedInASubclassOfAnotherPackage [

	| subclass |
	subclass := (class << #ChanelFakeSubclass)
		            package: extensionPackage name;
		            install.
	subclass compile: 'variable ^ variable'.

	self runCleaner.

	self assertVariablesOf: class equals: #( variable )
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveVariableUsedInAnExtension [

	class compile: 'variable ^ variable' classified: self extensionProtocolName.

	self runCleaner.

	self assertVariablesOf: class equals: #( variable )
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testDoesNotRemoveVariableWithPragma [

	class compile: 'initialize
	<ignoreUnusedVariables: #( variable )>
	super initialize'.

	self runCleaner.

	self assertVariablesOf: class equals: #( variable ).
	self assertEmpty: class class slots
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testPragmaDoesNotProtectTheVariablesOfOtherClasses [

	| otherClass |
	otherClass := self createClassNamed: #ChanelFakeOtherClass.
	class compile: 'initialize
	<ignoreUnusedVariables: #( variable )>
	super initialize'.

	self runCleaner.

	self assertVariablesOf: class equals: #( variable ).
	self assertEmpty: otherClass slots
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testRemoveUnusedVariables [

	class addClassVarNamed: #SharedVariable.
	class compile: 'foo ^ 1'.

	self runCleaner.

	self assertEmpty: class slots.
	self assertEmpty: class class slots.
	self deny: (class hasClassVarNamed: #SharedVariable).
	self assert: class new foo equals: 1
]

{ #category : 'tests' }
ChanelUnusedVariablesCleanerTest >> testRemoveVariableOnlySetToNilInInitialize [
	"The cleaner removing the nil assignations has to run before."

	class compile: 'initialize
	super initialize.
	variable := nil'.

	Chanel perfume: { package } using: {
			ChanelUnusedVariablesCleaner.
			ChanelNilAssignationInInitializeCleaner }.

	self assertEmpty: class slots
]
