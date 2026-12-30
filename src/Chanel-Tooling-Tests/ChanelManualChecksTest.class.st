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
ChanelManualChecksTest >> testAbstractMethodNotImplemented [

	| subclass |
	class compile: 'foo
	^ self subclassResponsibility'.
	self markAbstract: class.
	subclass := self createSubclass: 'Concrete'.
	self assert: self checks abstractMethodsNotImplemented asArray equals: { (subclass name , '>>#foo') }.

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

	self assert: self checks abstractMethodsNotImplemented asArray equals: { (subclass name , ' class>>#foo') }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testBaselineCanBeAtPackageRoot [

	self createSubclassOf: BaselineOf named: #BaselineOfChanelFake.

	self assert: self checks classesAtPackageRoot asArray equals: { class }
]

{ #category : 'tests' }
ChanelManualChecksTest >> testClassAtPackageRoot [

	self createClassInTag.

	self assert: self checks classesAtPackageRoot asArray equals: { class }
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
ChanelManualChecksTest >> testContents [

	package packageComment: 'I have a comment'.

	self assert: self checks contents equals: 'Classes without comment (1): ' , class name , String lf , 'Classes at the root of their package (1): ' , class name , String lf
]

{ #category : 'tests' }
ChanelManualChecksTest >> testContentsWithoutResult [

	self assert: (ChanelManualChecks on: {  }) contents equals: 'Nothing to check'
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
ChanelManualChecksTest >> testPackageWithoutComment [

	self assert: self checks packagesWithoutComment asArray equals: { package name }.

	package packageComment: 'I have a comment'.
	self assertEmpty: self checks packagesWithoutComment
]

{ #category : 'tests' }
ChanelManualChecksTest >> testTestClassDoesNotNeedComment [

	class comment: 'I have a comment'.
	self createTestCaseNamed: #ChanelFakeWithoutCommentTest.

	self assertEmpty: self checks classesWithoutComment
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
