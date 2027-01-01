Class {
	#name : 'ChanelManualChecksTest',
	#superclass : 'ChanelAbstractCleanerTest',
	#category : 'Chanel-Tooling-Tests-Checks',
	#package : 'Chanel-Tooling-Tests',
	#tag : 'Checks'
}

{ #category : 'helpers' }
ChanelManualChecksTest >> checks [

	^ ChanelManualChecks on: { package }
]

{ #category : 'helpers' }
ChanelManualChecksTest >> createClassInTag [

	^ ((Object << #ChanelFakeInTag)
		   tag: 'Tag';
		   package: package name) install
]

{ #category : 'helpers' }
ChanelManualChecksTest >> createSubclass: aString [
	"The superclass has the variables already."

	^ class classInstaller make: [ :builder |
			  builder
				  superclass: class;
				  name: (class name , aString) asSymbol;
				  package: package name ]
]

{ #category : 'accessing' }
ChanelManualChecksTest >> fakeVariableNames [
	"I do not use a literal symbol, because it would count as a sender of the accessors."

	^ { 'chanelVariableWithAccessors' asSymbol }
]

{ #category : 'helpers' }
ChanelManualChecksTest >> markAbstract: aClass [

	aClass class compile: 'isAbstract
	^ self name = ' , aClass name printString
]

{ #category : 'running' }
ChanelManualChecksTest >> setUp [

	super setUp.
	class := self createDefaultClass
]

{ #category : 'tests' }
ChanelManualChecksTest >> testAbstractMethodNotDeclared [

	(self createSubclass: 'One') compile: 'foo
	^ 1'.
	(self createSubclass: 'Two') compile: 'foo
	^ 2'.
	self assert: self checks abstractMethodsNotDeclared asArray equals: { (class name , '>>#foo') }.

	self createSubclass: 'Three'.
	self assertEmpty: self checks abstractMethodsNotDeclared
]

{ #category : 'tests' }
ChanelManualChecksTest >> testAbstractMethodNotDeclaredIgnoresMethodsOfTraits [

	| trait |
	trait := self createTraitNamed: #ChanelFakeTrait.
	trait compile: 'foo
	^ 1'.
	(self createSubclass: 'One') setTraitComposition: trait asTraitComposition.
	(self createSubclass: 'Two') setTraitComposition: trait asTraitComposition.
	self assertEmpty: self checks abstractMethodsNotDeclared
]

{ #category : 'tests' }
ChanelManualChecksTest >> testAbstractMethodNotImplemented [

	| subclass |
	class compile: 'foo
	^ self subclassResponsibility'.
	self markAbstract: class.
	subclass := self createSubclass: 'Concrete'.
	self assert: self checks abstractMethodsNotImplemented asArray equals: { (subclass name , ' [#foo]') }.

	subclass compile: 'foo
	^ 1'.
	self assertEmpty: self checks abstractMethodsNotImplemented
]

{ #category : 'tests' }
ChanelManualChecksTest >> testAbstractMethodNotImplementedOnClassSide [

	| subclass |
	class class compile: 'foo
	^ self subclassResponsibility'.
	self markAbstract: class.
	subclass := self createSubclass: 'Concrete'.

	self assert: self checks abstractMethodsNotImplemented asArray equals: { (subclass name , ' class [#foo]') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testAbstractMethodOutsideOfTesting [

	class
		compile: 'isFoo
	self subclassResponsibility'
		classified: 'accessing'.

	self assert: self checks methodsOutsideOfTesting asArray equals: { (class name , '>>#isFoo [accessing]') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testAbstractMethodsNotImplementedAreGroupedByClass [

	| subclass |
	class
		compile: 'foo
	^ self subclassResponsibility';
		compile: 'bar: anObject
	^ self subclassResponsibility'.
	self markAbstract: class.
	subclass := self createSubclass: 'Concrete'.

	self assert: self checks abstractMethodsNotImplemented asArray equals: { (subclass name , ' [#bar:, #foo]') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testBaselineCanBeAtPackageRoot [

	self createSubclassOf: BaselineOf named: #BaselineOfChanelFake.

	self assert: self checks classesAtPackageRoot asArray equals: { class }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testBaselineDoesNotNeedPackageComment [

	| baselinePackage |
	baselinePackage := self class packageOrganizer ensurePackage: 'BaselineOfChanelFake'.
	[ self assertEmpty: (ChanelManualChecks on: { baselinePackage }) packagesWithoutComment ] ensure: [ baselinePackage removeFromSystem ]
]

{ #category : 'tests' }
ChanelManualChecksTest >> testClassAtPackageRoot [

	self createClassInTag.

	self assert: self checks classesAtPackageRoot asArray equals: { class }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testClassCommentWithKnownNames [

	class comment: 'I create OrderedCollections with a chanelBlock: I send #select: and collect:as: to aCollection of URLs, and I am tested with SUnit.'.
	class addInstVarNamed: 'chanelBlock'.
	self assertEmpty: self checks classCommentsWithUnknownNames
]

{ #category : 'tests' }
ChanelManualChecksTest >> testClassCommentWithNameOfPragma [

	class comment: 'I use the methods with the pragma #chanelFakePragma.'.
	self assert: self checks classCommentsWithUnknownNames asArray equals: { (class name , ' [chanelFakePragma]') }.

	class compile: 'foo
	<chanelFakePragma>'.
	self assertEmpty: self checks classCommentsWithUnknownNames
]

{ #category : 'tests' }
ChanelManualChecksTest >> testClassCommentWithRemovedVariables [

	class addInstVarNamed: 'chanelFirst'.
	(self createSubclass: 'One') comment: 'I speak about my state.

Note: this is not a variable.

## Variables

Only some of them matter.

### Instance variables

- **chanelFirst** (`Object`): an inherited one.
- **chanelRemoved** (`Collection of Object`): one that does not exist anymore.
- chanelOther: another one.

## Usage

- size: not a variable.'.
	self assert: self checks classCommentsWithRemovedVariables asArray equals: { (class name , 'One [chanelOther, chanelRemoved]') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testClassCommentWithRemovedVariablesInOldFormat [

	class addInstVarNamed: 'chanelFirst'.
	class comment: 'I am a class.

Instance Variables
	chanelFirst:		<Object>
	chanelRemoved:		<Object>

chanelRemoved
	- the one that does not exist anymore'.
	self assert: self checks classCommentsWithRemovedVariables asArray equals: { (class name , ' [chanelRemoved]') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testClassCommentWithUnknownNames [

	class comment: 'I replace ChanelMissingClass and I send #chanelmissing and chanelMissingMessage: to it.'.
	self assert: self checks classCommentsWithUnknownNames asArray equals: { (class name , ' [ChanelMissingClass, chanelMissingMessage:, chanelmissing]') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testClassCommentWithoutSomeVariables [

	class
		addInstVarNamed: 'chanelFirst';
		addInstVarNamed: 'chanelSecond'.
	class comment: 'I do not describe my state.'.
	self assertEmpty: self checks classCommentsWithoutSomeVariables.

	class comment: '## Variables
- chanelFirst: the first one
- chanelVariableWithAccessors: the one of the default class'.
	self assert: self checks classCommentsWithoutSomeVariables asArray equals: { (class name , ' [chanelSecond]') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testClassNotMarkedAbstract [

	class compile: 'foo
	^ self subclassResponsibility'.
	self assert: self checks classesNotMarkedAbstract asArray equals: { class }.

	self markAbstract: class.
	self assertEmpty: self checks classesNotMarkedAbstract
]

{ #category : 'tests' }
ChanelManualChecksTest >> testClassWithoutComment [

	self assert: self checks classesWithoutComment asArray equals: { class }.

	class comment: 'I have a comment'.
	self assertEmpty: self checks classesWithoutComment
]

{ #category : 'tests' }
ChanelManualChecksTest >> testClassesWithSameComment [

	| other |
	other := self createSubclass: 'Other'.
	class comment: 'I have a comment'.
	other comment: 'I have another comment'.
	self assertEmpty: self checks classesWithSameComment.

	other comment: 'I have a comment'.
	self assertCollection: self checks classesWithSameComment hasSameElements: {
			class.
			other }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testContents [

	package packageComment: 'I have a comment'.

	self assert: self checks contents equals: 'Classes without comment (1): ' , class name , String lf , 'Classes at the root of their package (1): ' , class name , String lf
]

{ #category : 'tests' }
ChanelManualChecksTest >> testContentsWithoutResult [

	self assert: (ChanelManualChecks on: {  }) contents equals: 'Nothing to check'
]

{ #category : 'tests' }
ChanelManualChecksTest >> testExtensionCanBeOutsideOfTesting [

	class
		compile: 'isFoo
	^ true'
		classified: self extensionProtocolName.

	self assertEmpty: self checks methodsOutsideOfTesting
]

{ #category : 'tests' }
ChanelManualChecksTest >> testHelperCanBeOutsideOfTesting [

	class
		compile: 'isFoo
	^ true'
		classified: 'helpers'.

	self assertEmpty: self checks methodsOutsideOfTesting
]

{ #category : 'tests' }
ChanelManualChecksTest >> testIsAbstractMethodAlwaysFalse [

	self markAbstract: class.
	self assertEmpty: self checks isAbstractMethodsAlwaysFalse.

	class class compile: 'isAbstract
	^ self class = ' , class name.
	self assert: self checks isAbstractMethodsAlwaysFalse asArray equals: { (class name , ' class>>#isAbstract') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testIsAbstractMethodComparingAnotherClass [

	| subclass |
	subclass := self createSubclass: 'Renamed'.
	#( '^ self = ' '^ self == ' '^ self name = #' '^ super isAbstract or: [ self = ' ) do: [ :start |
			| end |
			end := (start includes: $[)
				       ifTrue: [ ' ]' ]
				       ifFalse: [ '' ].
			subclass class compile: 'isAbstract
	' , start , class name , end.
			self assert: self checks isAbstractMethodsComparingAnotherClass asArray equals: { (subclass name , ' class>>#isAbstract') }.

			subclass class compile: 'isAbstract
	' , start , subclass name , end.
			self assertEmpty: self checks isAbstractMethodsComparingAnotherClass ]
]

{ #category : 'tests' }
ChanelManualChecksTest >> testIsAbstractMethodComparingNameOfClass [

	| subclass |
	subclass := self createSubclass: 'Renamed'.
	subclass class compile: 'isAbstract
	^ self name = ' , subclass name , ' name'.
	self assertEmpty: self checks isAbstractMethodsComparingAnotherClass.

	subclass class compile: 'isAbstract
	^ self name = ' , class name , ' name'.
	self assert: self checks isAbstractMethodsComparingAnotherClass asArray equals: { (subclass name , ' class>>#isAbstract') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testIsAbstractMethodComparingSeveralClasses [

	| subclass |
	subclass := self createSubclass: 'Abstract'.
	class class compile: 'isAbstract
	^ self = ' , class name , ' or: [ self = ' , subclass name , ' ]'.
	self assertEmpty: self checks isAbstractMethodsComparingAnotherClass
]

{ #category : 'tests' }
ChanelManualChecksTest >> testIsAbstractMethodComparingSomethingElse [

	class class compile: 'isAbstract
	^ self = self someClass'.
	self assertEmpty: self checks isAbstractMethodsComparingAnotherClass
]

{ #category : 'tests' }
ChanelManualChecksTest >> testManifestIsIgnored [

	package packageComment: 'I have a comment'.

	self assert: self checks definedClasses asArray equals: { class }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testMethodOfTheOnlySubclassIsNotToDeclare [

	(self createSubclass: 'One') compile: 'foo
	^ 1'.

	self assertEmpty: self checks abstractMethodsNotDeclared
]

{ #category : 'tests' }
ChanelManualChecksTest >> testMethodOutsideOfTesting [

	class
		compile: 'hasFoo
	^ true'
		classified: 'accessing'.
	class class
		compile: 'isFoo: anObject
	^ true'
		classified: 'accessing'.
	self assertCollection: self checks methodsOutsideOfTesting hasSameElements: {
			(class name , '>>#hasFoo [accessing]').
			(class name , ' class>>#isFoo: [accessing]') }.

	class
		compile: 'hasFoo
	^ true'
		classified: 'testing'.
	class class
		compile: 'isFoo: anObject
	^ true'
		classified: 'testing - foo'.
	self assertEmpty: self checks methodsOutsideOfTesting
]

{ #category : 'tests' }
ChanelManualChecksTest >> testMethodOutsideOfTestingWithOtherName [

	class
		compile: 'issues
	^ 1'
		classified: 'accessing'.
	class
		compile: 'hash
	^ 1'
		classified: 'comparing'.

	self assertEmpty: self checks methodsOutsideOfTesting
]

{ #category : 'tests' }
ChanelManualChecksTest >> testOverrideInProtocolOfOverriddenMethodCanBeOutsideOfTesting [

	| subclass |
	class
		compile: 'isFoo
	^ true'
		classified: 'accessing'.
	subclass := self createSubclass: 'One'.
	subclass
		compile: 'isFoo
	^ false'
		classified: 'accessing'.
	self assert: self checks methodsOutsideOfTesting asArray equals: { (class name , '>>#isFoo [accessing]') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testPackageWithDefaultComment [

	package packageComment: TheManifestBuilder manifestClassComment.
	self assert: self checks packagesWithoutComment asArray equals: { package name }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testPackageWithOldDefaultComment [

	package packageComment: 'I store metadata for this package. These meta data are used by other tools such as the SmalllintManifestChecker and the critics Browser'.
	self assert: self checks packagesWithoutComment asArray equals: { package name }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testPackageWithoutComment [

	self assert: self checks packagesWithoutComment asArray equals: { package name }.

	package packageComment: 'I have a comment'.
	self assertEmpty: self checks packagesWithoutComment
]

{ #category : 'tests' }
ChanelManualChecksTest >> testPrivateMethodCanBeOutsideOfTesting [

	class
		compile: 'isFoo
	^ true'
		classified: 'private'.

	self assertEmpty: self checks methodsOutsideOfTesting
]

{ #category : 'tests' }
ChanelManualChecksTest >> testSetterCanBeOutsideOfTesting [

	class
		compile: 'isFoo: aBoolean
	aBoolean printString'
		classified: 'accessing'.

	self assertEmpty: self checks methodsOutsideOfTesting
]

{ #category : 'tests' }
ChanelManualChecksTest >> testTestClassDoesNotNeedComment [

	class comment: 'I have a comment'.
	self createTestCaseNamed: #ChanelFakeWithoutCommentTest.

	self assertEmpty: self checks classesWithoutComment
]

{ #category : 'tests' }
ChanelManualChecksTest >> testTestingMethodWithoutBoolean [

	class
		compile: 'priority
	^ 3'
		classified: 'testing';
		compile: 'level
	^ 3'
		classified: 'accessing';
		compile: 'isFoo
	^ true'
		classified: 'testing';
		compile: 'isBar
	^ self foo = 3'
		classified: 'testing'.
	self assert: self checks testingMethodsWithoutBoolean asArray equals: { (class name , '>>#priority') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testTestingMethodWithoutBooleanCanFollowOverriddenMethod [

	class
		compile: 'priority
	^ self subclassResponsibility'
		classified: 'testing'.
	(self createSubclass: 'One')
		compile: 'priority
	^ 1'
		classified: 'testing'.
	self assertEmpty: self checks testingMethodsWithoutBoolean
]

{ #category : 'tests' }
ChanelManualChecksTest >> testTestsAreNotToDeclare [

	class := self createTestCaseNamed: #ChanelFakeAbstractTest.
	(self createSubclass: 'One') compile: 'testFoo
	^ 1'.
	(self createSubclass: 'Two') compile: 'testFoo
	^ 2'.

	self assertEmpty: self checks abstractMethodsNotDeclared
]

{ #category : 'tests' }
ChanelManualChecksTest >> testTraitDoesNotNeedToBeMarkedAbstract [

	self createDefaultTrait compile: 'foo
	^ self subclassResponsibility'.

	self assertEmpty: self checks classesNotMarkedAbstract
]

{ #category : 'tests' }
ChanelManualChecksTest >> testVariableOnlyInUnsentAccessors [

	class compile: 'chanelVariableWithAccessors
	^ chanelVariableWithAccessors'.
	class compile: 'chanelVariableWithAccessors: anObject
	chanelVariableWithAccessors := anObject'.

	self assert: self checks variablesOnlyInUnsentAccessors asArray equals: { (class name , '.chanelVariableWithAccessors') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testVariableUsedInOtherMethod [

	class compile: 'chanelVariableWithAccessors
	^ chanelVariableWithAccessors'.
	class compile: 'foo
	^ chanelVariableWithAccessors printString'.

	self assertEmpty: self checks variablesOnlyInUnsentAccessors
]

{ #category : 'tests' }
ChanelManualChecksTest >> testVariableWithAccessorInLiteralArray [

	class compile: 'chanelVariableWithAccessors
	^ chanelVariableWithAccessors'.
	class compile: 'foo
	^ #( #chanelVariableWithAccessors )'.

	self assertEmpty: self checks variablesOnlyInUnsentAccessors
]

{ #category : 'tests' }
ChanelManualChecksTest >> testVariableWithAccessorInNestedLiteralArray [

	class compile: 'chanelVariableWithAccessors
	^ chanelVariableWithAccessors'.
	class compile: 'foo
	^ [ #( #( 1 #chanelVariableWithAccessors ) ) ]'.

	self assertEmpty: self checks variablesOnlyInUnsentAccessors
]

{ #category : 'tests' }
ChanelManualChecksTest >> testVariableWithSentAccessor [

	class compile: 'chanelVariableWithAccessors
	^ chanelVariableWithAccessors'.
	class compile: 'foo
	^ self chanelVariableWithAccessors'.

	self assertEmpty: self checks variablesOnlyInUnsentAccessors
]
