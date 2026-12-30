"
I remove the instance variables, the class-instance variables and the shared variables that no method reads or writes.

The conditions for the cleanings to by applied are:
- No method of the class, of its subclasses or of their extensions uses the variable.
- The variable is not in a trait or in a shared pool.
- The variable is not a special slot.
- No symbol or string of the packages to clean has the name of the variable, because it could be used by name.
- The variable is not in a pragma `<ignoreUnusedVariables: #( variable )>`, or `<ignoreUnusedClassVariables: #( SharedVariable )>` for a shared variable. The pragma can be in any method of the class. For a class-instance variable, it has to be on the class side.

Warnings:
A removed variable can be needed by another project, or by saved objects. Add the pragma to keep it.

## Variables

### Instance variables

- **namesInLiterals** (`Set of String`): the symbols and the strings in the methods of the packages to clean. It is `nil` until I find an unused variable.
"
Class {
	#name : 'ChanelUnusedVariablesCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#instVars : [
		'namesInLiterals'
	],
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'reporting' }
ChanelUnusedVariablesCleaner class >> describe: aCleanerReport on: aStream [

	aCleanerReport removedVariableNames ifEmpty: [ ^ self ].
	aStream << '	CHECK ' << aCleanerReport removedVariableNames size printString << ', the removed variable can be needed by another project or by saved objects: '
	<< (', ' join: aCleanerReport removedVariableNames).
	aStream lf
]

{ #category : 'reporting' }
ChanelUnusedVariablesCleaner class >> describeWorkLeftIn: aReport on: aStream [
	"A variable whose name is in a literal can be used by name, so the user has to decide."

	| cleaner variables |
	cleaner := self configuration: (Chanel new
			            packages: aReport packages;
			            yourself).
	variables := cleaner unusedVariables select: [ :variable | cleaner isNamedInLiteral: variable ].
	variables ifEmpty: [ ^ self ].
	aStream << 'Unused variables, not removed because a literal has their name: ' << (', ' join: (variables collect: [ :variable | aReport nameOfVariable: variable ]) asArray sorted).
	aStream lf
]

{ #category : 'accessing' }
ChanelUnusedVariablesCleaner class >> group [

	^ #deadCode
]

{ #category : 'accessing' }
ChanelUnusedVariablesCleaner class >> requirements [
	"These cleaners can remove the last use of a variable."

	^ {
		  ChanelNilAssignationInInitializeCleaner.
		  ChanelRemoveUnusedNodesFromASTCleaner.
		  ChanelDuplicatedMethodFromTraitCleaner.
		  ChanelRemoveMethodsWithEquivalentInSuperClassCleaner }
]

{ #category : 'cleaning' }
ChanelUnusedVariablesCleaner >> clean [

	self unusedVariables
		reject: [ :variable | self isNamedInLiteral: variable ]
		thenDo: [ :variable | self removeVariable: variable ]
]

{ #category : 'testing' }
ChanelUnusedVariablesCleaner >> isIgnored: aVariable [
	"The critiques of Pharo use the same pragmas."

	| selector |
	selector := aVariable isClassVariable
		            ifTrue: [ #ignoreUnusedClassVariables: ]
		            ifFalse: [ #ignoreUnusedVariables: ].
	^ aVariable definingClass methods anySatisfy: [ :method |
		  method pragmas anySatisfy: [ :pragma | pragma selector = selector and: [ (pragma argumentAt: 1) anySatisfy: [ :name | name asSymbol = aVariable name asSymbol ] ] ] ]
]

{ #category : 'testing' }
ChanelUnusedVariablesCleaner >> isNamedInLiteral: aVariable [

	^ self namesInLiterals includes: aVariable name asString
]

{ #category : 'accessing' }
ChanelUnusedVariablesCleaner >> namesInLiterals [
	"I am computed only if there is an unused variable, because I need the AST of all the methods. The ignored methods can also use a variable by its name."

	^ namesInLiterals ifNil: [
			  namesInLiterals := Set new.
			  self configuration allLocalMethods do: [ :method |
					  (self nodesToSearchIn: method ast)
						  select: [ :node | node isLiteralNode and: [ node value isString ] ]
						  thenDo: [ :node | namesInLiterals add: node value asString ] ].
			  namesInLiterals ]
]

{ #category : 'accessing' }
ChanelUnusedVariablesCleaner >> nodesToSearchIn: aMethodNode [
	"The pragmas that protect a variable of a class should not protect the variables of the other classes."

	^ aMethodNode body allChildren , ((aMethodNode pragmas reject: [ :pragma | #( ignoreUnusedVariables: ignoreUnusedClassVariables: ) includes: pragma selector ]) flatCollect: #allChildren)
]

{ #category : 'cleaning' }
ChanelUnusedVariablesCleaner >> removeVariable: aVariable [

	('Removing the unused variable ' , aVariable name , ' of ' , aVariable definingClass name) record.
	aVariable isClassVariable
		ifTrue: [ aVariable definingClass removeClassVarNamed: aVariable name ]
		ifFalse: [ aVariable definingClass removeInstVarNamed: aVariable name ]
]

{ #category : 'accessing' }
ChanelUnusedVariablesCleaner >> unusedVariables [
	"The variables of a trait are used by the classes that have the trait, so I do not know if they are unused."

	^ (self configuration definedClasses reject: #isTrait) flatCollect: [ :class | (self variablesOf: class) select: [ :variable | variable usingMethods isEmpty and: [ (self isIgnored: variable) not ] ] ]
]

{ #category : 'accessing' }
ChanelUnusedVariablesCleaner >> variablesOf: aClass [
	"The special slots can have a behavior even if no method uses them, and the classes using a shared pool can be in another project."

	| slots |
	slots := {
		         aClass.
		         aClass class } flatCollect: [ :side | side slots select: [ :slot | slot definingClass == side and: [ slot class = InstanceVariableSlot ] ] ].
	^ aClass isPool
		  ifTrue: [ slots ]
		  ifFalse: [ slots , aClass classVariables ]
]
