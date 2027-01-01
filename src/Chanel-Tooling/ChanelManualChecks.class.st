"
I list what a person, or an agent, has to decide in packages: the cleaners cannot fix it, because the right answer depends on the project. For example, a class without comment needs somebody who knows its role. I change nothing in the packages.

`ChanelManualChecks class>>#on:` creates me, and `ChanelManualChecks>>#contents` returns a short text with one line for each check. The methods in the protocols that begin with `checks` return the results of one check.

## Implementation Notes

- A variable is in my results only if nothing in the image sends its accessors. They can still be used by a project that is not loaded.
- A comment can be outdated and name only things that exist. I do not find these ones.
- To add a check, write a method that returns its results and add it to `ChanelManualChecks>>#checks`.

## Variables

### Instance variables

- **knownNames** (`IdentitySet of Symbol`): the names of the globals, of the methods, of the pragmas and of the projects of the image, to find the unknown names in the comments. It is `nil` until a check needs it.
- **packages** (`Collection of Package`): the packages to check.
- **sentSelectors** (`IdentitySet of Symbol`): most of the selectors that the image sends, to avoid a slow search for each accessor. It is `nil` until a check needs it.
"
Class {
	#name : 'ChanelManualChecks',
	#superclass : 'Object',
	#instVars : [
		'packages',
		'sentSelectors',
		'knownNames'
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
	"Return each class without subclasses that inherits abstract methods and does not implement them, with the names of these methods."

	^ (self classesMissingAbstractMethods reject: [ :class | self looksAbstract: class ]) flatCollect: [ :class |
			  | methods |
			  methods := self abstractMethodsOf: class.
			  {
				  class.
				  class class } flatCollect: [ :side |
					  self resultFor: side with: (methods
							   select: [ :method | method methodClass isMeta = side isMeta ]
							   thenCollect: [ :method | method selector printString ]) ] ]
]

{ #category : 'private' }
ChanelManualChecks >> abstractMethodsOf: aClass [
	"Return the abstract methods of the class, its own and the ones it inherits without implementing them, on both sides."

	^ {
		  aClass.
		  aClass class } flatCollect: [ :side | (side allSelectors collect: [ :selector | side lookupSelector: selector ] as: Array) select: [ :method | method isSubclassResponsibility ] ]
]

{ #category : 'private' }
ChanelManualChecks >> allVariableNamesOf: aClass [

	^ aClass allInstVarNames , aClass class allInstVarNames , aClass allClassVarNames asArray
]

{ #category : 'testing' }
ChanelManualChecks >> canContainTestingMethods: aProtocolName [
	"A method is private on purpose, so it can stay there. The helpers of the tests too."

	^ (#( 'testing' 'helper' ) anySatisfy: [ :name | aProtocolName includesSubstring: name ]) or: [ aProtocolName beginsWith: 'private' ]
]

{ #category : 'accessing' }
ChanelManualChecks >> checks [
	"Return an association for each check, from its title to its results."

	^ {
		  ('Classes without comment' -> self classesWithoutComment).
		  ('Class comments with unknown names' -> self classCommentsWithUnknownNames).
		  ('Class comments without some of the variables' -> self classCommentsWithoutSomeVariables).
		  ('Class comments with variables that do not exist' -> self classCommentsWithRemovedVariables).
		  ('Classes with the same comment' -> self classesWithSameComment).
		  ('Packages without comment' -> self packagesWithoutComment).
		  ('Classes at the root of their package' -> self classesAtPackageRoot).
		  ('Methods beginning with is or has outside of the protocol testing' -> self methodsOutsideOfTesting).
		  ('Methods in the protocol testing that do not return a boolean' -> self testingMethodsWithoutBoolean).
		  ('Classes not marked abstract' -> self classesNotMarkedAbstract).
		  ('Methods isAbstract that are always false' -> self isAbstractMethodsAlwaysFalse).
		  ('Methods isAbstract that compare with another class' -> self isAbstractMethodsComparingAnotherClass).
		  ('Abstract methods not implemented' -> self abstractMethodsNotImplemented).
		  ('Abstract methods not declared' -> self abstractMethodsNotDeclared).
		  ('Variables used only by accessors without senders' -> self variablesOnlyInUnsentAccessors) }
]

{ #category : 'checks - documentation' }
ChanelManualChecks >> classCommentsWithRemovedVariables [
	"Return the classes whose comment describes variables that neither the class nor its superclasses have."

	^ self commentedClassesWith: [ :class |
			  | variables |
			  variables := self allVariableNamesOf: class.
			  (self variablesDescribedIn: class comment) reject: [ :name | variables includes: name ] ]
]

{ #category : 'checks - documentation' }
ChanelManualChecks >> classCommentsWithUnknownNames [
	"A comment that names a class, a method or a variable that does not exist is often outdated."

	^ self commentedClassesWith: [ :class | self unknownNamesInCommentOf: class ]
]

{ #category : 'checks - documentation' }
ChanelManualChecks >> classCommentsWithoutSomeVariables [
	"A comment does not have to describe the variables, so I look only at the ones that speak about them."

	^ self commentedClassesWith: [ :class |
			  (class comment includesSubstring: 'variables' caseSensitive: false)
				  ifTrue: [ (self variableNamesOf: class) reject: [ :name | class comment includesSubstring: name ] ]
				  ifFalse: [ #(  ) ] ]
]

{ #category : 'private' }
ChanelManualChecks >> classNamesComparedIn: aMethod [
	"Return the names of the classes that the method compares with self, such as in self = MyClass, or with its name, such as in self name = #MyClass."

	| comparisons |
	comparisons := aMethod ast allChildren select: [ :node | node isMessage and: [ (#( #= #'==' ) includes: node selector) and: [ (self withoutNameMessage: node receiver) isSelfVariable ] ] ].
	^ (comparisons collect: [ :node | self withoutNameMessage: node arguments first ])
		  select: [ :node | node isLiteralNode or: [ node isVariable and: [ node name first isUppercase ] ] ]
		  thenCollect: [ :node |
				  node isLiteralNode
					  ifTrue: [ node value asString ]
					  ifFalse: [ node name asString ] ]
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
ChanelManualChecks >> classesWithSameComment [
	"A comment that several classes have is often the copy of another one. The test classes often have the same template, so I ignore them."

	| classes comments |
	classes := self commentedClasses reject: #isTestCase.
	comments := classes collect: #comment as: Bag.
	^ classes select: [ :class | (comments occurrencesOf: class comment) > 1 ]
]

{ #category : 'checks - documentation' }
ChanelManualChecks >> classesWithoutComment [
	"A test class needs a comment only if something is not obvious, so I ignore them."

	^ self definedClasses reject: [ :class | class isTestCase or: [ class hasComment ] ]
]

{ #category : 'private' }
ChanelManualChecks >> commentedClasses [

	^ self definedClasses select: #hasComment
]

{ #category : 'private' }
ChanelManualChecks >> commentedClassesWith: aBlock [
	"Return the name of each class with a comment for which the block returns names, followed by these names."

	^ self commentedClasses flatCollect: [ :class | self resultFor: class with: (aBlock value: class) ]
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
ChanelManualChecks >> hasComment: aPackage [
	"Pharo gives a comment to the manifests it creates. The text changed with the versions, but this sentence is in all of them."

	^ aPackage packageComment isEmptyOrNil not and: [ (aPackage packageComment includesSubstring: 'These meta data are used by other tools such as the SmalllintManifestChecker') not ]
]

{ #category : 'checks - abstraction' }
ChanelManualChecks >> isAbstractMethodsAlwaysFalse [
	"On the class side, self class is a metaclass. It is never the class, so the class is not abstract."

	^ self isAbstractMethodsSatisfying: [ :method | method ast allChildren anySatisfy: [ :node | node isMessage and: [ node selector = #class and: [ node receiver isSelfVariable ] ] ] ]
]

{ #category : 'checks - abstraction' }
ChanelManualChecks >> isAbstractMethodsComparingAnotherClass [
	"The other class is often left from a copy or a rename. A method that compares several classes is right if one of them is its own class."

	^ self isAbstractMethodsSatisfying: [ :method |
			  | names |
			  names := self classNamesComparedIn: method.
			  names isNotEmpty and: [ (names includes: method methodClass instanceSide name) not ] ]
]

{ #category : 'private' }
ChanelManualChecks >> isAbstractMethodsSatisfying: aBlock [

	^ (self classes collect: #class)
		  select: [ :side | (side includesSelector: #isAbstract) and: [ aBlock value: side >> #isAbstract ] ]
		  thenCollect: [ :side | self nameOf: #isAbstract in: side ]
]

{ #category : 'testing' }
ChanelManualChecks >> isInProtocolOfOverriddenMethod: aMethod [

	| superclass overriddenMethod |
	superclass := aMethod methodClass superclass ifNil: [ ^ false ].
	overriddenMethod := (superclass lookupSelector: aMethod selector) ifNil: [ ^ false ].
	^ overriddenMethod protocolName = aMethod protocolName
]

{ #category : 'testing' }
ChanelManualChecks >> isKnownName: aString [
	"The name can be in the plural, or be before a colon of the sentence."

	^ {
		  aString.
		  (aString withoutSuffix: 's').
		  (aString withoutSuffix: ':') } anySatisfy: [ :name | self knownNames includes: name asSymbol ]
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
ChanelManualChecks >> isTitle: aLine [
	"Return true for a title of Microdown, or for the title of the variables in the old template of Pharo."

	^ (aLine matchesRegex: '#+ .*') or: [ aLine matchesRegexIgnoringCase: '((shared|instance|class|class.instance) )?variables\:?' ]
]

{ #category : 'private' }
ChanelManualChecks >> knownNames [
	"The names of the packages are here because a comment often names the project of a package, such as SUnit."

	^ knownNames ifNil: [
			  knownNames := IdentitySet new.
			  knownNames addAll: Smalltalk globals keys.
			  SystemNavigation default allMethods do: [ :method |
					  knownNames add: method selector.
					  knownNames addAll: (method pragmas collect: #selector) ].
			  Smalltalk globals allClasses do: [ :class | knownNames addAll: ((class package name substrings: '-') collect: #asSymbol) ].
			  knownNames ]
]

{ #category : 'private' }
ChanelManualChecks >> localMethodsSelect: aBlock [

	^ self definedClasses flatCollect: [ :class |
			  {
				  class.
				  class class } flatCollect: [ :side | side localMethods asArray select: aBlock ] ]
]

{ #category : 'testing' }
ChanelManualChecks >> looksAbstract: aClass [

	^ aClass subclasses isNotEmpty or: [ aClass hasAbstractMethods ]
]

{ #category : 'testing' }
ChanelManualChecks >> looksLikeCode: aString [
	"The names after a # are code, and the words with an uppercase letter inside too. The plural of an acronym, such as URLs, and the names of arguments, such as aString, are not names to find."

	(aString beginsWith: '#') ifTrue: [ ^ true ].
	(aString matchesRegex: 'an?[A-Z].*') ifTrue: [ ^ false ].
	^ (aString allButFirst anySatisfy: #isUppercase) and: [ aString allButLast anySatisfy: #isLowercase ]
]

{ #category : 'checks - organization' }
ChanelManualChecks >> methodsOutsideOfTesting [
	"Return the methods whose name begins with is or has and that seem to answer a boolean, but that are not in the protocol testing. I ignore the overrides that follow the protocol of the method they override."

	^ (self localMethodsSelect: [ :method | self shouldBeInTesting: method ]) collect: [ :method | (self nameOf: method selector in: method methodClass) , ' [' , method protocolName , ']' ]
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
	"The comment of a baseline would only say that it loads the project."

	^ packages
		  reject: [ :package | (package name beginsWith: 'BaselineOf') or: [ self hasComment: package ] ]
		  thenCollect: [ :package | package name ]
]

{ #category : 'private' }
ChanelManualChecks >> resultFor: aClass with: aCollectionOfNames [
	"Return a collection with the name of the class followed by the names. It is empty if there are no names."

	^ aCollectionOfNames
		  ifEmpty: [ #(  ) ]
		  ifNotEmpty: [ :names | { (aClass name , ' [' , (', ' join: names asArray sort) , ']') } ]
]

{ #category : 'testing' }
ChanelManualChecks >> returnsOtherLiteralThanBoolean: aMethod [

	^ aMethod ast allChildren anySatisfy: [ :node | node isReturn and: [ node value isLiteralNode and: [ (#( true false nil ) includes: node value value) not ] ] ]
]

{ #category : 'testing' }
ChanelManualChecks >> returnsValue: aMethod [
	"A setter such as #isVisible: returns nothing. An abstract method returns nothing either, but its implementations do."

	^ aMethod isSubclassResponsibility or: [ aMethod ast allChildren anySatisfy: #isReturn ]
]

{ #category : 'private' }
ChanelManualChecks >> selectorsInAllSubclassesOf: aClass [
	"The tests are not a part of the protocol that the subclasses share. The methods that come from a trait are the protocol of the trait."

	| selectors |
	selectors := aClass subclasses collect: [ :subclass | subclass localMethods collect: #selector as: Set ] as: Array.
	^ (selectors reduce: [ :common :others | common intersection: others ]) reject: [ :selector | selector beginsWith: 'test' ]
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

{ #category : 'checks - organization' }
ChanelManualChecks >> testingMethodsWithoutBoolean [
	"Return the methods of the protocol testing that return a literal other than a boolean. I ignore the overrides that follow the protocol of the method they override, and nil because it can be the answer of a method that is not finished."

	^ (self localMethodsSelect: [ :method | method protocolName = #testing and: [ (self returnsOtherLiteralThanBoolean: method) and: [ (self isInProtocolOfOverriddenMethod: method) not ] ] ]) collect: [
		  :method | self nameOf: method selector in: method methodClass ]
]

{ #category : 'private' }
ChanelManualChecks >> unknownNamesInCommentOf: aClass [

	| variables names |
	variables := self allVariableNamesOf: aClass.
	names := (aClass comment allRegexMatches: '#?[A-Za-z][A-Za-z0-9:]*') asSet select: [ :name | self looksLikeCode: name ].
	^ (names collect: [ :name | name withoutPrefix: '#' ]) reject: [ :name | (variables includes: (name withoutSuffix: ':')) or: [ self isKnownName: name ] ]
]

{ #category : 'private' }
ChanelManualChecks >> variableDescribedBy: aLine [
	"Return the name of the variable that the line describes, or nil. The line is an item such as `- **name** (`Type`): role` or `- name: role`, or comes from the old template of Pharo, such as `name: <Type>`."

	#( '(-|\*) +[*`]*([A-Za-z_][A-Za-z0-9_]*)[*`]*( *\(.*\))? *\:.*' '(\**)([A-Za-z_][A-Za-z0-9_]*)\s*\:\s*<.*' ) do: [ :expression |
			| matcher |
			matcher := expression asRegex.
			(matcher matches: aLine) ifTrue: [ ^ matcher subexpression: 3 ] ].
	^ nil
]

{ #category : 'private' }
ChanelManualChecks >> variableNamesOf: aClass [

	^ aClass instVarNames , aClass class instVarNames , aClass classVarNames
]

{ #category : 'private' }
ChanelManualChecks >> variablesDescribedIn: aComment [
	"Return the names that the parts of the comment about variables describe."

	| names isAboutVariables |
	names := OrderedCollection new.
	isAboutVariables := false.
	aComment linesDo: [ :untrimmedLine |
			| line |
			line := untrimmedLine trimBoth.
			(self isTitle: line)
				ifTrue: [ isAboutVariables := line includesSubstring: 'variables' caseSensitive: false ]
				ifFalse: [ isAboutVariables ifTrue: [ (self variableDescribedBy: line) ifNotNil: [ :name | names add: name ] ] ] ].
	^ names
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

{ #category : 'private' }
ChanelManualChecks >> withoutNameMessage: aNode [
	"Return the node that receives the message name, or the node itself if it is something else."

	^ (aNode isMessage and: [ aNode selector = #name ])
		  ifTrue: [ aNode receiver ]
		  ifFalse: [ aNode ]
]
