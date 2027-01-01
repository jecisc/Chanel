Class {
	#name : 'ChanelReportTest',
	#superclass : 'ChanelAbstractCleanerTest',
	#category : 'Chanel-Tests-Report',
	#package : 'Chanel-Tests',
	#tag : 'Report'
}

{ #category : 'helpers' }
ChanelReportTest >> assertNamesToCheck: aCollectionOfNames in: aReport [

	self assert: (aReport changesToCheck collect: #name as: Array) equals: aCollectionOfNames
]

{ #category : 'helpers' }
ChanelReportTest >> assertNilAssignationIsNotToCheck [

	| report |
	report := self runGroup: #initialization.

	self assertEmpty: report changesToCheck.
	self deny: ((class >> #initialize) sourceCode includesSubstring: 'nil')
]

{ #category : 'helpers' }
ChanelReportTest >> assertNilAssignationIsToCheck [

	self assertNamesToCheck: { (class name , '>>#initialize') } in: (self runGroup: #initialization)
]

{ #category : 'helpers' }
ChanelReportTest >> compileInExtensionPackage: aString [
	"Compile a method in a class of a package that is not cleaned."

	| library |
	library := Object classInstaller make: [ :builder |
			           builder
				           superclass: Object;
				           name: #ChanelReportLibraryFake;
				           package: extensionPackage name ].
	library compile: aString classified: 'testing'
]

{ #category : 'helpers' }
ChanelReportTest >> compileInitializeWithNil [

	class
		addInstVarNamed: 'item';
		compile: 'initialize
	super initialize.
	item := nil'
		classified: 'initialization'
]

{ #category : 'helpers' }
ChanelReportTest >> runGroup: aSymbol [

	^ self runGroup: aSymbol forPharo: Float infinity
]

{ #category : 'helpers' }
ChanelReportTest >> runGroup: aSymbol forPharo: aNumber [

	^ ChanelReport new
		  packages: { package };
		  group: aSymbol;
		  minimalPharoVersion: aNumber;
		  run;
		  yourself
]

{ #category : 'running' }
ChanelReportTest >> setUp [

	super setUp.
	class := self createDefaultClass
]

{ #category : 'tests' }
ChanelReportTest >> testAliasUnknownFromAClassOfAUsedPackageIsToCheck [
	"The receiver comes from a package that is not cleaned, but the cleaned code uses this package."

	| report |
	self compileInExtensionPackage: 'isEmpty ^ true'.
	class compile: 'toCheck ^ ChanelReportLibraryFake new notEmpty' classified: 'accessing'.

	report := self runGroup: #expressions.
	self assertNamesToCheck: { (class name , '>>#toCheck') } in: report.
	self assert: (report contents includesSubstring: 'ChanelReportLibraryFake')
]

{ #category : 'tests' }
ChanelReportTest >> testAliasUnknownFromAClassOfThePackageIsToCheck [

	class compile: 'isEmpty ^ true' classified: 'testing'.
	class compile: 'toCheck ^ self items notEmpty' classified: 'accessing'.
	(class canUnderstand: #isNotEmpty) ifTrue: [ ^ self skip ].

	self assertNamesToCheck: { (class name , '>>#toCheck') } in: (self runGroup: #expressions)
]

{ #category : 'tests' }
ChanelReportTest >> testAliasWithoutPartialClassIsNotToCheck [

	| report |
	class compile: 'toCheck ^ self items notEmpty' classified: 'accessing'.

	report := self runGroup: #expressions.

	self assertEmpty: report changesToCheck.
	self assert: (report contents includesSubstring: 'ChanelMethodAliasesCleaner: 1 changed')
]

{ #category : 'tests' }
ChanelReportTest >> testChangeOfProtocolToCheckShowsTheProtocols [

	| contents |
	class compile: 'printOn: aStream aStream << ''fake''' classified: 'accessing'.

	contents := (self runGroup: #protocols) contentsOfChangesToCheck.

	self assert: (contents includesSubstring: 'Protocol: accessing becomes printing').
	self deny: (contents includesSubstring: '--- becomes')
]

{ #category : 'tests' }
ChanelReportTest >> testChangeToCheckKeepsTheCodeBeforeAllTheCleaners [

	| change report |
	class
		compile: 'toCheck
	| temporary |
	temporary := #tag.
	^ 1'
		classified: 'accessing'.

	report := self runGroup: #deadCode.

	self assertNamesToCheck: { (class name , '>>#toCheck') } in: report.
	change := report changesToCheck first.
	self assert: (change oldState sourceCode includesSubstring: 'temporary := #tag').
	self deny: (change newState sourceCode includesSubstring: '#tag').
	self assert: (report contentsOfChangesToCheck includesSubstring: '--- becomes').
	self deny: (report contentsOfChangesToCheck includesSubstring: 'Protocol:')
]

{ #category : 'tests' }
ChanelReportTest >> testClassesOfAUsedPackageAreNotListedWithoutChangeToCheck [

	self compileInExtensionPackage: 'isEmpty ^ true'.
	class compile: 'foo ^ ChanelReportLibraryFake new' classified: 'accessing'.

	self deny: ((self runGroup: #expressions) contents includesSubstring: 'ChanelReportLibraryFake')
]

{ #category : 'tests' }
ChanelReportTest >> testClassifiedMethodsAreNamed [

	class compile: 'asItems ^ 1'.

	self assert: ((self runGroup: #protocols) contents includesSubstring: class name , '>>#asItems -> converting')
]

{ #category : 'tests' }
ChanelReportTest >> testCleanerThatFailsKeepsTheReportOfTheOthers [

	| cleaner contents |
	cleaner := self createSubclassOf: ChanelAbstractCleaner named: #ChanelFakeFailingCleaner.
	cleaner class compile: 'group ^ #deadCode' classified: 'accessing'.
	cleaner compile: 'clean self error: ''Broken''' classified: 'cleaning'.
	class compile: 'method | temporary | temporary := 1. ^ 2' classified: 'accessing'.

	contents := (self runGroup: #deadCode) contents.
	self assert: (contents includesSubstring: 'ChanelFakeFailingCleaner FAILED: Error: Broken').
	self assert: (contents includesSubstring: 'ChanelUnreadTemporaryCleaner: 1 changed')
]

{ #category : 'tests' }
ChanelReportTest >> testCleanerThatFailsWithoutChangeIsNamed [

	| cleaner contents |
	cleaner := self createSubclassOf: ChanelAbstractCleaner named: #ChanelFakeFailingCleaner.
	cleaner class compile: 'group ^ #deadCode' classified: 'accessing'.
	cleaner compile: 'clean self error: ''Broken''' classified: 'cleaning'.

	contents := (self runGroup: #deadCode) contents.
	self assert: (contents includesSubstring: 'ChanelFakeFailingCleaner FAILED').
	self deny: (contents includesSubstring: 'Nothing to change')
]

{ #category : 'tests' }
ChanelReportTest >> testCloseToOnANumberIsNotToCheck [

	| report testClass |
	testClass := self createTestCaseNamed: #ChanelReportFakeTest.
	testClass compile: 'toCheck self assert: (self width closeTo: 3)' classified: 'helpers'.

	report := self runGroup: #tests.

	self assertEmpty: report changesToCheck.
	self assert: (report contents includesSubstring: 'ChanelTestEqualityCleaner: 1 changed')
]

{ #category : 'tests' }
ChanelReportTest >> testCloseToUnknownFromAClassOfThePackageIsToCheck [
	"`assert:closeTo:` sends `closeTo:precision:` to the value."

	| report testClass |
	testClass := self createTestCaseNamed: #ChanelReportFakeTest.
	class compile: 'closeTo: anObject ^ true' classified: 'comparing'.
	testClass compile: 'toCheck self assert: (self bounds closeTo: 3)' classified: 'helpers'.

	report := self runGroup: #tests.

	self assertNamesToCheck: { (testClass name , '>>#toCheck') } in: report.
	self assert: (report contents includesSubstring: 'Classes that understand closeTo: but not closeTo:precision:: ' , class name)
]

{ #category : 'tests' }
ChanelReportTest >> testContentsOfChangedMethods [

	| contents lines |
	class
		compile: 'first | temporary | ^ 1' classified: 'accessing';
		compile: 'printOn: aStream super printOn: aStream' classified: 'printing';
		compile: 'third ^ 3' classified: 'accessing'.
	contents := (self runGroup: #deadCode) contentsOfChangedMethods.
	lines := contents lines.
	self assert: (lines at: (lines indexOf: '## ChanelMethodsOnlyCallingSuperCleaner') + 1) equals: class name , '>>#printOn: (removed)'.
	self assert: (lines includes: class name , '>>#first').
	self deny: (contents includesSubstring: '>>#third')
]

{ #category : 'tests' }
ChanelReportTest >> testDenyEmptyFromPharo12IsNotToCheck [

	| report testClass |
	testClass := self createTestCaseNamed: #ChanelReportFakeTest.
	class compile: 'isEmpty ^ true' classified: 'testing'.
	testClass compile: 'toCheck self deny: self items isEmpty' classified: 'helpers'.

	report := self runGroup: #tests forPharo: 12.

	self assertEmpty: report changesToCheck.
	self assert: (report contents includesSubstring: 'ChanelTestEmptyAssertionsCleaner: 1 changed')
]

{ #category : 'tests' }
ChanelReportTest >> testDenyEmptyUnknownFromAClassOfThePackageIsToCheck [
	"`denyEmpty:` sends `isNotEmpty` to the value before Pharo 12."

	| report testClass |
	testClass := self createTestCaseNamed: #ChanelReportFakeTest.
	class compile: 'isEmpty ^ true' classified: 'testing'.
	testClass compile: 'toCheck self deny: self items isEmpty' classified: 'helpers'.
	(class canUnderstand: #isNotEmpty) ifTrue: [ ^ self skip ].

	report := self runGroup: #tests forPharo: 11.

	self assertNamesToCheck: { (testClass name , '>>#toCheck') } in: report.
	self assert: (report contents includesSubstring: 'Classes that understand isEmpty but not isNotEmpty: ' , class name)
]

{ #category : 'tests' }
ChanelReportTest >> testEmptyConditionalUnknownFromAClassOfAUsedPackageIsToCheck [

	self compileInExtensionPackage: 'isEmpty ^ true'.
	class compile: 'toCheck | log | log := ChanelReportLibraryFake new. log isEmpty ifTrue: [ self foo ] ifFalse: [ log bar ]' classified: 'accessing'.

	self assertNamesToCheck: { (class name , '>>#toCheck') } in: (self runGroup: #expressions)
]

{ #category : 'tests' }
ChanelReportTest >> testExistsOfAClassOfAUsedPackageIsToCheck [

	self compileInExtensionPackage: 'exists ^ true'.
	class compile: 'toCheck ChanelReportLibraryFake new exists ifTrue: [ self foo ]' classified: 'accessing'.

	self assertNamesToCheck: { (class name , '>>#toCheck') } in: (self runGroup: #expressions)
]

{ #category : 'tests' }
ChanelReportTest >> testExistsOfAClassWithoutIfExistsIsToCheck [

	| contents |
	class
		compile: 'exists ^ true' classified: 'testing';
		compile: 'toCheck self exists ifTrue: [ self foo ]' classified: 'accessing'.

	contents := (self runGroup: #expressions) contents.
	self assert: (contents includesSubstring: 'the receiver can be an instance of a class that does not understand the new message').
	self assert: (contents includesSubstring: 'Classes that understand exists but not ifExists:, ifAbsent: or ifExists:ifAbsent:: ' , class name)
]

{ #category : 'tests' }
ChanelReportTest >> testExistsOfAFileIsNotToCheck [

	class compile: 'toCheck self file exists ifTrue: [ self foo ]' classified: 'accessing'.

	self deny: ((self runGroup: #expressions) contents includesSubstring: 'CHECK')
]

{ #category : 'tests' }
ChanelReportTest >> testFusedMessageOnACollectionIsNotToCheck [

	class compile: 'toCheck ^ (self items select: [ :item | item isActive ]) size' classified: 'accessing'.

	self assertEmpty: (self runGroup: #expressions) changesToCheck
]

{ #category : 'tests' }
ChanelReportTest >> testFusedMessageUnknownFromAClassOfThePackageIsToCheck [

	| report |
	class compile: 'select: aBlock ^ #(  )' classified: 'enumerating'.
	class compile: 'toCheck ^ (self items select: [ :item | item isActive ]) size' classified: 'accessing'.

	report := self runGroup: #expressions.

	self assertNamesToCheck: { (class name , '>>#toCheck') } in: report.
	self assert: (report contents includesSubstring: 'Classes that understand select: but not count:: ' , class name)
]

{ #category : 'tests' }
ChanelReportTest >> testIgnoredOverridesOfMethodsOutsideOfThePackagesAreNotListed [

	class compile: 'printOn: aStream <ignoreChanel> aStream << ''fake''' classified: 'accessing'.

	self deny: ((self runGroup: #protocols) contents includesSubstring: class name)
]

{ #category : 'tests' }
ChanelReportTest >> testMethodsStillUnclassifiedAreListed [

	class compile: 'chanelUnknownSelector ^ 1'.
	class compile: 'chanelIgnoredSelector <ignoreChanel> ^ 1'.

	self assert: ((self runGroup: #protocols) contents includesSubstring: 'Methods still unclassified: ' , class name , '>>#chanelUnknownSelector' , String lf)
]

{ #category : 'tests' }
ChanelReportTest >> testMinOfAMessageIsToCheck [

	class compile: 'toCheck ^ self items next > 10 ifTrue: [ 10 ] ifFalse: [ self items next ]' classified: 'accessing'.

	self assert: ((self runGroup: #conditionals) contents includesSubstring: 'a value was evaluated twice, it can have side effects')
]

{ #category : 'tests' }
ChanelReportTest >> testMinOfANumberIsNotToCheck [

	class compile: 'notToCheck: anObject ^ anObject > 10 ifTrue: [ 10 ] ifFalse: [ anObject ]' classified: 'accessing'.

	self deny: ((self runGroup: #conditionals) contents includesSubstring: 'CHECK')
]

{ #category : 'tests' }
ChanelReportTest >> testMinOfUnknownValuesIsToCheck [

	class compile: 'toCheck: anObject with: anotherObject ^ anObject > anotherObject ifTrue: [ anotherObject ] ifFalse: [ anObject ]' classified: 'accessing'.

	self assert: ((self runGroup: #conditionals) contents includesSubstring: 'the values can be something else than numbers, such as strings or points')
]

{ #category : 'tests' }
ChanelReportTest >> testNegatedComparisonIsToCheck [

	class compile: 'toCheck ^ (self items < 3) not' classified: 'accessing'.

	self assertNamesToCheck: { (class name , '>>#toCheck') } in: (self runGroup: #expressions)
]

{ #category : 'tests' }
ChanelReportTest >> testNewMessageAlreadySentToAnotherReceiverIsToCheck [
	"The method sends #ifEmpty: before the cleaning, but not to the same receiver."

	class
		compile: 'isEmpty ^ true' classified: 'testing';
		compile: 'toCheck self items ifEmpty: [ ^ self ]. self isEmpty ifTrue: [ self foo ] ifFalse: [ self bar ]' classified: 'accessing'.

	self assertNamesToCheck: { (class name , '>>#toCheck') } in: (self runGroup: #expressions)
]

{ #category : 'tests' }
ChanelReportTest >> testNilAssignationIsNotToCheck [
	"The accessors and the creation of instances on the class side cannot give a value to the variable before #initialize."

	self compileInitializeWithNil.
	class
		compile: 'item ^ item ifNil: [ item := 3 ]' classified: 'accessing';
		compile: 'item: anObject item := anObject' classified: 'accessing'.
	class class compile: 'newItem ^ self basicNew initialize; yourself' classified: 'instance creation'.

	self assertNilAssignationIsNotToCheck
]

{ #category : 'tests' }
ChanelReportTest >> testNilAssignationIsToCheckWhenACascadeFillsTheInstanceBefore [

	self compileInitializeWithNil.
	class compile: 'item: anObject item := anObject' classified: 'accessing'.
	class class compile: 'item: anObject ^ self basicNew item: anObject; initialize; yourself' classified: 'instance creation'.

	self assertNilAssignationIsToCheck
]

{ #category : 'tests' }
ChanelReportTest >> testNilAssignationIsToCheckWhenASubclassAssignsTheVariableBefore [

	| subclass |
	self compileInitializeWithNil.
	subclass := self createSubclassOf: class named: (self defaultClassName , 'Subclass') asSymbol.
	subclass
		compile: 'initialize
	item := 3.
	super initialize'
		classified: 'initialization'.

	self assertNilAssignationIsToCheck
]

{ #category : 'tests' }
ChanelReportTest >> testNilAssignationIsToCheckWhenAnOverrideAssignsTheVariable [
	"The #initialize of the superclass could call the override."

	self compileInitializeWithNil.
	class compile: 'printOn: aStream item := aStream' classified: 'printing'.

	self assertNilAssignationIsToCheck
]

{ #category : 'tests' }
ChanelReportTest >> testNilAssignationIsToCheckWhenAnotherObjectInitializesTheInstance [

	self compileInitializeWithNil.
	class class compile: 'reset: anInstance anInstance initialize' classified: 'initialization'.

	self assertNilAssignationIsToCheck
]

{ #category : 'tests' }
ChanelReportTest >> testNilAssignationIsToCheckWhenInitializeCallsAMethodAssigningTheVariable [

	class
		addInstVarNamed: 'item';
		compile: 'initialize
	super initialize.
	self fillItem.
	item := nil'
		classified: 'initialization';
		compile: 'fillItem item := 3' classified: 'initialization'.

	self assertNilAssignationIsToCheck
]

{ #category : 'tests' }
ChanelReportTest >> testNilAssignationIsToCheckWhenInitializeGivesAnotherValue [

	class
		addInstVarNamed: 'item';
		compile: 'initialize
	super initialize.
	item := 3.
	item := nil'
		classified: 'initialization'.

	self assertNilAssignationIsToCheck
]

{ #category : 'tests' }
ChanelReportTest >> testNilAssignationIsToCheckWhenTheInstanceInitializesItself [

	self compileInitializeWithNil.
	class compile: 'reset self initialize' classified: 'initialization'.

	self assertNilAssignationIsToCheck
]

{ #category : 'tests' }
ChanelReportTest >> testNilAssignationOfAnInheritedVariableIsToCheck [

	| subclass |
	class addInstVarNamed: 'item'.
	subclass := self createSubclassOf: class named: (self defaultClassName , 'Subclass') asSymbol.
	subclass
		compile: 'initialize
	super initialize.
	item := nil'
		classified: 'initialization'.

	self assertNamesToCheck: { (subclass name , '>>#initialize') } in: (self runGroup: #initialization)
]

{ #category : 'tests' }
ChanelReportTest >> testNothingToChange [

	class compile: 'items ^ 1' classified: 'accessing'.

	self assert: (self runGroup: #deadCode) contents equals: 'Nothing to change' , String lf
]

{ #category : 'tests' }
ChanelReportTest >> testOverrideOfAMethodOutsideOfThePackagesIsToCheckWhenItsProtocolIsCommon [

	class
		compile: 'printOn: aStream aStream << ''fake''' classified: 'accessing';
		compile: 'hash ^ 1' classified: 'random'.

	self assertNamesToCheck: { (class name , '>>#printOn:') } in: (self runGroup: #protocols)
]

{ #category : 'tests' }
ChanelReportTest >> testOverridesOfDeprecatedMethodsOutsideOfThePackagesAreListed [

	| superclass subclass |
	superclass := (Object << #ChanelFakeSuperclass package: extensionPackage name) install.
	superclass compile: 'items ^ 1' classified: 'accessing - deprecated'.
	subclass := self createSubclassOf: superclass named: #ChanelFakeSubclass.
	subclass compile: 'items ^ nil' classified: 'accessing'.

	self assert: ((self runGroup: #protocols) contents includesSubstring: '[accessing - deprecated] <- ChanelFakeSubclass [accessing]')
]

{ #category : 'tests' }
ChanelReportTest >> testProtocolsOfOverridesAreGroupedByOverriddenMethod [

	| subclass |
	subclass := self createSubclassOf: class named: (self defaultClassName , 'Subclass') asSymbol.
	class compile: 'items ^ 1' classified: 'reference'.
	subclass compile: 'items ^ nil' classified: 'accessing'.

	self assert: ((self runGroup: #protocols) contents includesSubstring: class name , '>>#items [reference] <- accessing (1)')
]

{ #category : 'tests' }
ChanelReportTest >> testReceiverEvaluatedTwiceIsToCheck [

	class compile: 'toCheck ^ self items next ifNotNil: [ self items next ]' classified: 'accessing'.

	self assertNamesToCheck: { (class name , '>>#toCheck') } in: (self runGroup: #conditionals)
]

{ #category : 'tests' }
ChanelReportTest >> testRemovedMethodWithACommentIsToCheck [

	| report |
	class
		compile: 'printOn: aStream
	"This comment would be lost"

	super printOn: aStream'
		classified: 'printing'.

	report := self runGroup: #deadCode.

	self assertNamesToCheck: { (class name , '>>#printOn:') } in: report.
	self assert: report changesToCheck first isRemoval
]

{ #category : 'tests' }
ChanelReportTest >> testRemovedMethodWithACommentLookingLikeCodeIsToCheck [
	"These words are valid code: a message sent to an unknown variable."

	class
		compile: 'printOn: aStream
	"Do nothing"

	super printOn: aStream'
		classified: 'printing'.

	self assertNamesToCheck: { (class name , '>>#printOn:') } in: (self runGroup: #deadCode)
]

{ #category : 'tests' }
ChanelReportTest >> testRemovedMethodWithCommentedOutCodeIsNotToCheck [

	| report |
	class
		compile: 'printOn: aStream
	"firstUnknownVariable := UnknownClass new"
	"aStream nextPutAll: self printString"

	super printOn: aStream'
		classified: 'printing'.

	report := self runGroup: #deadCode.

	self assertEmpty: report changesToCheck.
	self deny: (class includesSelector: #printOn:)
]

{ #category : 'tests' }
ChanelReportTest >> testRemovedMethodWithTheCommentOfTheSuperclassIsNotToCheck [

	| subclass report |
	subclass := self createSubclassOf: class named: (self defaultClassName , 'Subclass') asSymbol.
	class
		compile: 'items
	"Return the items that
	I hold."

	^ 1'
		classified: 'accessing'.
	subclass
		compile: 'items
	"Return the items that I hold."

	^ 1'
		classified: 'accessing'.

	report := self runGroup: #deadCode.

	self assertEmpty: report changesToCheck.
	self deny: (subclass includesSelector: #items)
]

{ #category : 'tests' }
ChanelReportTest >> testRemovedMethodWithoutCommentIsNotToCheck [

	| report |
	class compile: 'printOn: aStream super printOn: aStream' classified: 'printing'.

	report := self runGroup: #deadCode.

	self assertEmpty: report changesToCheck.
	self assert: (report contents includesSubstring: '1 changed')
]

{ #category : 'tests' }
ChanelReportTest >> testRemovedVariableIsToCheck [

	class addInstVarNamed: 'unusedVariable'.
	class compile: 'items ^ 1' classified: 'accessing'.

	self assert: ((self runGroup: #deadCode) contents includesSubstring: 'the removed variable can be needed by another project or by saved objects: ' , class name , '.unusedVariable')
]

{ #category : 'tests' }
ChanelReportTest >> testRenamedTestClassIsNamed [
	"The name of the class is not a symbol in my code, because the renaming would change it here too."

	| testClass |
	testClass := self createTestCaseNamed: 'ChanelReportFakeTests' asSymbol.
	testClass compile: 'testOne self assert: true' classified: 'tests'.

	self assert: ((self runGroup: #tests) contents includesSubstring: 'renamed ChanelReportFakeTests')
]

{ #category : 'tests' }
ChanelReportTest >> testSearchInACollectionIsToCheck [

	class compile: 'toCheck ^ (self items detect: [ :item | item isActive ] ifNone: [ nil ]) notNil' classified: 'accessing'.

	self assertNamesToCheck: { (class name , '>>#toCheck') } in: (self runGroup: #expressions).
	self assert: ((class >> #toCheck) sourceCode includesSubstring: 'anySatisfy:')
]

{ #category : 'tests' }
ChanelReportTest >> testUnknownGroupIsRefused [

	self
		should: [ ChanelReport new group: #unknown ]
		raise: Error
		whoseDescriptionIncludes: 'The groups are: protocols'
		description: 'The error should name the groups'
]

{ #category : 'tests' }
ChanelReportTest >> testUnreadTemporaryIsToCheckInTests [

	| testClass |
	testClass := self createTestCaseNamed: #ChanelReportFakeTest.
	testClass compile: 'testToCheck | temporary | temporary := 1. self assert: true' classified: 'tests'.

	self assertNamesToCheck: { 'ChanelReportFakeTest>>#testToCheck' } in: (self runGroup: #deadCode)
]

{ #category : 'tests' }
ChanelReportTest >> testUnreadTemporaryWithAMessageIsToCheck [

	| report |
	class compile: 'method | temporary | self bar. temporary := self foo. ^ 1' classified: 'accessing'.

	report := self runGroup: #deadCode.
	self assertNamesToCheck: { (class name , '>>#method') } in: report.
	self assert: (report contents includesSubstring: 'the message left from the assignment can be without effect')
]

{ #category : 'tests' }
ChanelReportTest >> testUnreadTemporaryWithoutMessageIsNotToCheck [

	| report |
	class compile: 'method | temporary | self bar. temporary := 1. ^ 1' classified: 'accessing'.

	report := self runGroup: #deadCode.
	self deny: (report contents includesSubstring: 'the message left from the assignment can be without effect')
]

{ #category : 'tests' }
ChanelReportTest >> testUnusedVariableNamedInLiteralIsListed [

	class addInstVarNamed: 'unusedVariable'.
	class compile: 'items ^ #( unusedVariable )' classified: 'accessing'.

	self assert: ((self runGroup: #deadCode) contents includesSubstring: 'Unused variables, not removed because a literal has their name: ' , class name , '.unusedVariable')
]

{ #category : 'tests' }
ChanelReportTest >> testWriteFile [

	| report contents |
	class
		compile: 'toCheck #tag. ^ 1' classified: 'accessing';
		compile: 'changed | temporary | ^ 1' classified: 'accessing'.
	report := Chanel perfume: { package } group: #deadCode forPharo: Float infinity.
	[
		contents := report file contents.
		self assert: (contents includesSubstring: report contentsOfChangesToCheck).
		self assert: (contents includesSubstring: report contentsOfChangedMethods).
		self assert: (report contents includesSubstring: report file fullName) ] ensure: [ report file ensureDelete ]
]

{ #category : 'tests' }
ChanelReportTest >> testWriteFileWithoutChangeToCheck [

	| report |
	class compile: 'changed | temporary | ^ 1' classified: 'accessing'.
	report := Chanel perfume: { package } group: #deadCode forPharo: Float infinity.
	[
		self assertEmpty: report changesToCheck.
		self assert: (report file contents includesSubstring: class name , '>>#changed') ] ensure: [ report file ensureDelete ]
]

{ #category : 'tests' }
ChanelReportTest >> testWriteNoFileWithoutChange [

	class compile: 'items ^ 1' classified: 'accessing'.
	self assert: (Chanel perfume: { package } group: #deadCode forPharo: Float infinity) file isNil
]
