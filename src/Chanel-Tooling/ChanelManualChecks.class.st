"
I list what a person, or an agent, has to decide in packages: the cleaners cannot fix it, because the right answer depends on the project. For example, a class without comment needs somebody who knows its role. I change nothing in the packages.

`ChanelManualChecks class>>#on:` creates me, and `ChanelManualChecks>>#contents` returns a short text with one line for each check. The methods in the protocols that begin with `checks` return the results of one check.

## Implementation Notes

- A variable is in my results only if nothing in the image sends its accessors. They can still be used by a project that is not loaded.
- To add a check, write a method that returns its results and add it to `ChanelManualChecks>>#checks`.

## Variables

### Instance variables

- **packages** (`Collection of Package`): the packages to check.
- **sentSelectors** (`IdentitySet of Symbol`): most of the selectors that the image sends, to avoid a slow search for each accessor. It is `nil` until a check needs it.
"
Class {
	#name : 'ChanelManualChecks',
	#superclass : 'Object',
	#instVars : [
		'packages',
		'sentSelectors'
	],
	#category : 'Chanel-Tooling-Checks',
	#package : 'Chanel-Tooling',
	#tag : 'Checks'
}

{ #category : 'instance creation' }
ChanelManualChecks class >> on: aCollectionOfPackages [

	^ self new
		  packages: aCollectionOfPackages;
		  yourself
]

{ #category : 'checks - abstraction' }
ChanelManualChecks >> abstractMethodsNotDeclared [
	"Return the methods that all the direct subclasses of a class implement, but that the class does not understand."

	^ (self classes select: [ :class | class subclasses size > 1 ]) flatCollect: [ :class |
			  {
				  class.
				  class class } flatCollect: [ :side |
					  (self selectorsInAllSubclassesOf: side)
						  reject: [ :selector | side canUnderstand: selector ]
						  thenCollect: [ :selector | self nameOf: selector in: side ] ] ]
]

{ #category : 'checks - abstraction' }
ChanelManualChecks >> abstractMethodsNotImplemented [
	"Return the abstract methods that a class without subclasses inherits and does not implement, with the class that should implement them."

	^ (self classesMissingAbstractMethods reject: [ :class | self looksAbstract: class ]) flatCollect: [ :class |
			  (self abstractMethodsOf: class) collect: [ :method |
					  self nameOf: method selector in: (method methodClass isMeta
							   ifTrue: [ class class ]
							   ifFalse: [ class ]) ] ]
]

{ #category : 'private' }
ChanelManualChecks >> abstractMethodsOf: aClass [
	"Return the abstract methods of the class, its own and the ones it inherits without implementing them, on both sides."

	^ {
		  aClass.
		  aClass class } flatCollect: [ :side | (side allSelectors collect: [ :selector | side lookupSelector: selector ] as: Array) select: [ :method | method isSubclassResponsibility ] ]
]

{ #category : 'testing' }
ChanelManualChecks >> canContainTestingMethods: aProtocolName [
	"A method is private on purpose, so it can stay there."

	^ (aProtocolName includesSubstring: 'testing') or: [ aProtocolName beginsWith: 'private' ]
]

{ #category : 'accessing' }
ChanelManualChecks >> checks [
	"Return an association for each check, from its title to its results."

	^ {
		  ('Classes without comment' -> self classesWithoutComment).
		  ('Packages without comment' -> self packagesWithoutComment).
		  ('Classes at the root of their package' -> self classesAtPackageRoot).
		  ('Methods beginning with is or has outside of the protocol testing' -> self methodsOutsideOfTesting).
		  ('Classes not marked abstract' -> self classesNotMarkedAbstract).
		  ('Abstract methods not implemented' -> self abstractMethodsNotImplemented).
		  ('Abstract methods not declared' -> self abstractMethodsNotDeclared).
		  ('Variables used only by accessors without senders' -> self variablesOnlyInUnsentAccessors) }
]

{ #category : 'private' }
ChanelManualChecks >> classes [
	"It is normal that a trait does not implement the methods it requires, so I ignore the traits when I look at the methods and the variables."

	^ self definedClasses reject: #isTrait
]

{ #category : 'checks - organization' }
ChanelManualChecks >> classesAtPackageRoot [
	"The root of a package is the category with the name of the package. A baseline is alone in its package, so it does not need a tag."

	^ self definedClasses select: [ :class | class category asString = class package name asString and: [ (class inheritsFrom: BaselineOf) not ] ]
]

{ #category : 'private' }
ChanelManualChecks >> classesMissingAbstractMethods [

	^ self classes select: [ :class | class isAbstract not and: [ (self abstractMethodsOf: class) isNotEmpty ] ]
]

{ #category : 'checks - abstraction' }
ChanelManualChecks >> classesNotMarkedAbstract [
	"Return the classes that have abstract methods, and that define one of them or have subclasses, but whose #isAbstract returns false."

	^ self classesMissingAbstractMethods select: [ :class | self looksAbstract: class ]
]

{ #category : 'checks - documentation' }
ChanelManualChecks >> classesWithoutComment [
	"A test class needs a comment only if something is not obvious, so I ignore them."

	^ self definedClasses reject: [ :class | class isTestCase or: [ class hasComment ] ]
]

{ #category : 'accessing' }
ChanelManualChecks >> contents [
	"Return the text to read: one line for each check that found something, with the number of results and their names."

	| checks |
	checks := self checks reject: [ :check | check value isEmpty ].
	checks ifEmpty: [ ^ 'Nothing to check' ].
	^ String streamContents: [ :stream |
			  checks do: [ :check |
					  stream << check key << ' (' << check value size asString << '): '.
					  (check value collect: #asString as: Array) sort do: [ :name | stream << name ] separatedBy: [ stream << ', ' ].
					  stream lf ] ]
]

{ #category : 'private' }
ChanelManualChecks >> definedClasses [
	"The manifests hold the comments of the packages, so there is nothing to check in them."

	^ (packages flatCollect: [ :package | package definedClasses asArray ]) reject: [ :class | class inheritsFrom: PackageManifest ]
]

{ #category : 'testing' }
ChanelManualChecks >> isInProtocolOfOverriddenMethod: aMethod [

	| superclass overriddenMethod |
	superclass := aMethod methodClass superclass ifNil: [ ^ false ].
	overriddenMethod := (superclass lookupSelector: aMethod selector) ifNil: [ ^ false ].
	^ overriddenMethod protocolName = aMethod protocolName
]

{ #category : 'testing' }
ChanelManualChecks >> isNamedLikeTestingMethod: aSelector [
	"The uppercase letter excludes names such as #issues or #hash."

	^ #( 'is' 'has' ) anySatisfy: [ :prefix | (aSelector beginsWith: prefix) and: [ aSelector size > prefix size and: [ (aSelector at: prefix size + 1) isUppercase ] ] ]
]

{ #category : 'testing' }
ChanelManualChecks >> isOnlyInUnsentAccessors: aVariable [

	| methods |
	methods := aVariable usingMethods.
	^ methods isNotEmpty and: [ methods allSatisfy: [ :method | ((method selector asString copyWithout: $:) sameAs: aVariable name asString) and: [ (self isSent: method selector) not ] ] ]
]

{ #category : 'testing' }
ChanelManualChecks >> isSent: aSelector [
	"Searching the senders of a selector is slow, so I do it only when my list does not have it. The search finds more, such as the symbols of a literal array."

	^ (self sentSelectors includes: aSelector) or: [ aSelector senders isNotEmpty ]
]

{ #category : 'testing' }
ChanelManualChecks >> looksAbstract: aClass [

	^ aClass subclasses isNotEmpty or: [ aClass hasAbstractMethods ]
]

{ #category : 'checks - organization' }
ChanelManualChecks >> methodsOutsideOfTesting [
	"Return the methods whose name begins with is or has and that seem to answer a boolean, but that are not in the protocol testing. I ignore the overrides that follow the protocol of the method they override."

	^ self definedClasses flatCollect: [ :class |
			  {
				  class.
				  class class } flatCollect: [ :side |
					  side localMethods asArray
						  select: [ :method | self shouldBeInTesting: method ]
						  thenCollect: [ :method | (self nameOf: method selector in: side) , ' [' , method protocolName , ']' ] ] ]
]

{ #category : 'private' }
ChanelManualChecks >> nameOf: aSelector in: aClass [

	^ aClass name , '>>' , aSelector printString
]

{ #category : 'accessing' }
ChanelManualChecks >> packages: aCollectionOfPackages [

	packages := aCollectionOfPackages
]

{ #category : 'checks - documentation' }
ChanelManualChecks >> packagesWithoutComment [

	^ packages
		  select: [ :package | package packageComment isEmptyOrNil ]
		  thenCollect: [ :package | package name ]
]

{ #category : 'testing' }
ChanelManualChecks >> returnsValue: aMethod [
	"A setter such as #isVisible: returns nothing. An abstract method returns nothing either, but its implementations do."

	^ aMethod isSubclassResponsibility or: [ aMethod ast allChildren anySatisfy: #isReturn ]
]

{ #category : 'private' }
ChanelManualChecks >> selectorsInAllSubclassesOf: aClass [
	"The tests are not a part of the protocol that the subclasses share."

	^ (aClass subclasses first selectors reject: [ :selector | selector beginsWith: 'test' ]) select: [ :selector | aClass subclasses allSatisfy: [ :subclass | subclass includesSelector: selector ] ]
]

{ #category : 'private' }
ChanelManualChecks >> sentSelectors [
	"A symbol in a literal can be sent with #perform:, so it counts as a sender. A method has its own selector in its literals, so I ignore this one."

	^ sentSelectors ifNil: [
			  sentSelectors := IdentitySet new.
			  SystemNavigation default allMethods do: [ :method |
					  sentSelectors addAll: method messages.
					  method allLiterals
						  select: [ :literal | literal isSymbol and: [ literal ~~ method selector ] ]
						  thenDo: [ :literal | sentSelectors add: literal ] ].
			  sentSelectors ]
]

{ #category : 'testing' }
ChanelManualChecks >> shouldBeInTesting: aMethod [

	(self canContainTestingMethods: aMethod protocolName) ifTrue: [ ^ false ].
	(aMethod isExtension or: [ aMethod isTestMethod ]) ifTrue: [ ^ false ].
	(self isNamedLikeTestingMethod: aMethod selector) ifFalse: [ ^ false ].
	^ (self returnsValue: aMethod) and: [ (self isInProtocolOfOverriddenMethod: aMethod) not ]
]

{ #category : 'checks - variables' }
ChanelManualChecks >> variablesOnlyInUnsentAccessors [
	"Return the variables that only their own accessors use, when nothing in the image sends these accessors."

	| cleaner |
	cleaner := ChanelUnusedVariablesCleaner new.
	^ self classes flatCollect: [ :class |
			  (cleaner variablesOf: class)
				  select: [ :variable | self isOnlyInUnsentAccessors: variable ]
				  thenCollect: [ :variable | variable definingClass name , '.' , variable name ] ]
]
