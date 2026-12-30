Class {
	#name : 'ChanelASTCacheTest',
	#superclass : 'ChanelAbstractTest',
	#instVars : [
		'class'
	],
	#category : 'Chanel-Tests-Core',
	#package : 'Chanel-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
ChanelASTCacheTest >> setUp [

	super setUp.
	class := self class classInstaller make: [ :builder |
			         builder
				         name: #ChanelASTCacheTestSubject;
				         package: 'Package-Test-For-Chanel' ].
	class compile: 'changed ^ 1'.
	class compile: 'other ^ 2'
]

{ #category : 'running' }
ChanelASTCacheTest >> tearDown [

	class packageOrganizer packageNamed: 'Package-Test-For-Chanel' ifPresent: [ :package | package removeFromSystem ].
	super tearDown
]

{ #category : 'tests' }
ChanelASTCacheTest >> testInstallASTForgetsOnlyTheMethodThatWouldCallItself [

	ChanelASTCache during: [
			| method changedAST otherAST recursiveAST |
			method := class >> #changed.
			changedAST := method ast.
			otherAST := (class >> #other) ast.
			recursiveAST := class compiler
				                source: 'changed ^ self changed';
				                parse.
			changedAST statements first replaceWith: recursiveAST statements first.
			method installAST.
			self assert: class >> #changed identicalTo: method.
			self deny: method ast identicalTo: changedAST.
			self assert: (class >> #other) ast identicalTo: otherAST ]
]

{ #category : 'tests' }
ChanelASTCacheTest >> testInstallForgetsOnlyTheChangedMethod [

	ChanelASTCache during: [
			| changedAST otherAST |
			changedAST := (class >> #changed) ast.
			otherAST := (class >> #other) ast.
			changedAST install.
			self assert: (class >> #other) ast identicalTo: otherAST.
			self deny: (class >> #changed) ast identicalTo: changedAST ]
]

{ #category : 'tests' }
ChanelASTCacheTest >> testKeepsTheASTs [

	ChanelASTCache during: [
			(class >> #other) ast propertyAt: #chanelTest put: true.
			Smalltalk garbageCollect.
			self assert: ((class >> #other) ast hasProperty: #chanelTest) ]
]

{ #category : 'tests' }
ChanelASTCacheTest >> testRestoresTheSystemCache [

	| systemCache |
	systemCache := ChanelAST astCacheClass default.
	ChanelASTCache during: [ self deny: ChanelAST astCacheClass default identicalTo: systemCache ].
	self assert: ChanelAST astCacheClass default identicalTo: systemCache.
	self should: [ ChanelASTCache during: [ 1 / 0 ] ] raise: ZeroDivide.
	self assert: ChanelAST astCacheClass default identicalTo: systemCache
]
