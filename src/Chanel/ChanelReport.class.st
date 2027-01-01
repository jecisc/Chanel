"
I run the default cleaners of one group on packages, and I report the changes they made. My users read a short text instead of the diff of the whole cleaning: the number of changes of each cleaner, then only the changes that can alter the behavior of the code.

`Chanel class>>#perfume:group:forPharo:` creates me. The cleaners know which of their changes need a check, in `ChanelAbstractCleaner class>>#reasonToCheck:in:`.

## Implementation Notes

- I run the cleaners one by one, and I compare the methods of the packages before and after each one. This is how I know which cleaner made a change.
- A method can be changed by several cleaners. `#changesToCheck` returns one change for each method, from its code before the first cleaner to its code after the last one.

## Variables

### Instance variables

- **packages** (`Collection of Package`): the packages to clean.
- **group** (`Symbol`): the group of cleaners to run, one of `ChanelAbstractCleaner class>>#groups`.
- **minimalPharoVersion** (`Number`): the oldest Pharo version on which the cleaned code has to work.
- **cleanerReports** (`Collection of ChanelCleanerReport`): the result of each cleaner, in the order they ran.
- **startStates** (`Dictionary of String to ChanelMethodState`): the methods before the first cleaner, by name.
- **currentStates** (`Dictionary of String to ChanelMethodState`): the methods after the last cleaner that ran, by name.
- **reachableClasses** (`Set of Class`): the classes, on both sides, whose instances the cleaned code can receive. They come from the packages to clean and from the packages of the classes that the code references.
- **partialCollectionClasses** (`Set of Class`): the reachable classes that check emptiness, but do not understand all the messages that the cleaners can introduce.
- **file** (`FileReference`): the file with the code of the changes to check and the names of the changed methods. It is `nil` when no method changed, or when the file was not written.
"
Class {
	#name : 'ChanelReport',
	#superclass : 'Object',
	#instVars : [
		'packages',
		'group',
		'minimalPharoVersion',
		'cleanerReports',
		'startStates',
		'currentStates',
		'partialCollectionClasses',
		'file',
		'reachableClasses'
	],
	#category : 'Chanel-Report',
	#package : 'Chanel',
	#tag : 'Report'
}

{ #category : 'accessing' }
ChanelReport >> changeOf: aName from: oldStates to: newStates [

	^ ChanelMethodChange new
		  name: aName;
		  oldState: (oldStates at: aName);
		  newState: (newStates at: aName ifAbsent: [ nil ]);
		  yourself
]

{ #category : 'accessing' }
ChanelReport >> changesFrom: oldStates to: newStates [

	^ (oldStates keys sorted collect: [ :name | self changeOf: name from: oldStates to: newStates ]) select: #hasEffect
]

{ #category : 'accessing' }
ChanelReport >> changesToCheck [
	"Return for each method to check, one change from its code before the first cleaner to its code after the last one."

	| names |
	names := (cleanerReports flatCollect: [ :cleanerReport | cleanerReport changesToCheck collect: #name ]) asSet asArray sorted.
	^ names collect: [ :name | self changeOf: name from: startStates to: currentStates ]
]

{ #category : 'accessing' }
ChanelReport >> classNames [

	^ packages flatCollect: [ :package | package definedClasses asArray collect: #name ]
]

{ #category : 'accessing' }
ChanelReport >> classesImplementing: aSelector withoutUnderstanding: anotherSelector [
	"Return the reachable classes that implement the first message but do not understand the second one."

	^ reachableClasses select: [ :class | (class includesSelector: aSelector) and: [ (class canUnderstand: anotherSelector) not ] ]
]

{ #category : 'accessing' }
ChanelReport >> collectPartialCollectionClasses [
	"Return the reachable classes that implement a check on emptiness without understanding all the messages the cleaners can introduce."

	^ reachableClasses select: [ :class |
		  (#( isEmpty isNotEmpty notEmpty ) anySatisfy: [ :selector | class includesSelector: selector ]) and: [ (self messagesOnEmptiness allSatisfy: [ :selector | class canUnderstand: selector ]) not ] ]
]

{ #category : 'accessing' }
ChanelReport >> collectReachableClasses [
	"Return the classes that the receivers in the cleaned code can have: the ones of the packages, and the ones of the libraries that the code references. A library can return an instance of a class that the code does not name, so I take all the classes of its packages."

	| methods usedPackages |
	methods := startStates values collect: #method.
	usedPackages := (methods flatCollect: [ :method | method referencedClasses asArray collect: #package ]) asSet.
	^ (usedPackages asArray , packages asArray flatCollect: [ :package |
				   package definedClasses asArray flatCollect: [ :class |
							   {
								   class.
								   class class } ] ]) asSet
		  addAll: (methods collect: #methodClass);
		  yourself
]

{ #category : 'printing' }
ChanelReport >> contents [
	"Return the text to read after the cleaning: the changes of each cleaner, the ones to check, and what the cleaners cannot decide."

	^ String streamContents: [ :stream |
			  (cleanerReports allSatisfy: #isEmpty) ifTrue: [
					  stream << 'Nothing to change'.
					  stream lf ].
			  cleanerReports do: [ :cleanerReport | cleanerReport contentsOn: stream ].
			  cleanerReports do: [ :cleanerReport | cleanerReport cleaner describeWorkLeftIn: self on: stream ].
			  file ifNotNil: [
					  stream << 'Code of the changes to check, and names of the changed methods: ' << file fullName.
					  stream lf ] ]
]

{ #category : 'printing' }
ChanelReport >> contentsOfChangedMethods [
	"Return the names of the methods that each cleaner changed or removed."

	^ String streamContents: [ :stream |
			  (cleanerReports reject: [ :cleanerReport | cleanerReport changes isEmpty ]) do: [ :cleanerReport |
					  stream << '## ' << cleanerReport cleaner name.
					  stream lf.
					  cleanerReport changes do: [ :change |
							  stream << change name.
							  change isRemoval ifTrue: [ stream << ' (removed)' ].
							  stream lf ].
					  stream lf ] ]
]

{ #category : 'printing' }
ChanelReport >> contentsOfChangesToCheck [

	^ String streamContents: [ :stream |
			  self changesToCheck do: [ :change |
					  stream << '## ' << change name << ' - ' << (', ' join: (self namesOfCleanersToCheckFor: change)).
					  stream lf.
					  change isProtocolChange ifTrue: [
							  stream << 'Protocol: ' << change oldState protocolName << ' becomes ' << change newState protocolName.
							  stream lf ].
					  stream << change oldState sourceCode withUnixLineEndings.
					  stream lf.
					  change isCodeChange ifTrue: [
							  stream << '--- becomes'.
							  stream lf.
							  stream << (change isRemoval
								   ifTrue: [ 'REMOVED' ]
								   ifFalse: [ change newState sourceCode withUnixLineEndings ]).
							  stream lf ].
					  stream lf ] ]
]

{ #category : 'printing' }
ChanelReport >> contentsOfFile [

	^ String streamContents: [ :stream |
			  self changesToCheck ifNotEmpty: [
					  stream << '# Changes to check'.
					  stream
						  lf;
						  lf.
					  stream << self contentsOfChangesToCheck ].
			  stream << '# Changed methods'.
			  stream
				  lf;
				  lf.
			  stream << self contentsOfChangedMethods ]
]

{ #category : 'accessing' }
ChanelReport >> currentStates [

	^ currentStates
]

{ #category : 'printing' }
ChanelReport >> describeClassesImplementing: aSelector withoutUnderstanding: anotherSelector on: aStream [
	"Write the names of the reachable classes on which a cleaning that replaces the first message by the second one fails."

	(self classesImplementing: aSelector withoutUnderstanding: anotherSelector) ifNotEmpty: [ :classes |
			aStream << 'Classes that understand ' << aSelector << ' but not ' << anotherSelector << ': ' << (', ' join: (classes collect: #name) asArray sorted).
			aStream lf ]
]

{ #category : 'running' }
ChanelReport >> failureOf: aCleanerClass [
	"Run the cleaner and return the description of its error, or nil. An error should not lose the report of the other cleaners."

	^ [
		  Chanel perfume: packages using: { aCleanerClass } forPharo: minimalPharoVersion.
		  nil ]
		  on: Error
		  do: [ :error | error description ]
]

{ #category : 'accessing' }
ChanelReport >> file [
	"Return the file with the code of the changes to check and the names of the changed methods, or nil if no method changed."

	^ file
]

{ #category : 'accessing' }
ChanelReport >> group [

	^ group
]

{ #category : 'accessing' }
ChanelReport >> group: aSymbol [

	(ChanelAbstractCleaner groups includes: aSymbol) ifFalse: [
		self error: 'There is no group of cleaners named ' , aSymbol printString , '. The groups are: ' , (', ' join: ChanelAbstractCleaner groups) ].
	group := aSymbol
]

{ #category : 'testing' }
ChanelReport >> hasChangesToCheckFrom: aCollectionOfCleaners [

	^ cleanerReports anySatisfy: [ :cleanerReport | (aCollectionOfCleaners includes: cleanerReport cleaner) and: [ cleanerReport changesToCheck isNotEmpty ] ]
]

{ #category : 'initialization' }
ChanelReport >> initialize [

	super initialize.
	cleanerReports := #(  ).
	minimalPharoVersion := Float infinity
]

{ #category : 'accessing' }
ChanelReport >> messagesOnEmptiness [

	^ #( isEmpty isNotEmpty ifEmpty: ifNotEmpty: )
]

{ #category : 'accessing' }
ChanelReport >> messagesOnEmptinessSentIn: aMethodState [
	"Return the selectors with their duplicates, because a method can already send a message that a cleaner introduces for another receiver."

	^ aMethodState messages asArray
		  collect: [ :message |
				  message selector = #ifEmpty:ifNotEmpty:
					  ifTrue: [ #ifEmpty: ]
					  ifFalse: [ message selector ] ]
		  thenSelect: [ :selector | self messagesOnEmptiness includes: selector ]
]

{ #category : 'accessing' }
ChanelReport >> methodStates [

	| states |
	states := Dictionary new.
	packages do: [ :package |
			package methods
				reject: #isFromTrait
				thenDo: [ :method | states at: method printString put: (ChanelMethodState on: method) ] ].
	^ states
]

{ #category : 'accessing' }
ChanelReport >> methods [
	"Return the methods of the packages, after the last cleaner that ran."

	^ currentStates values collect: #method
]

{ #category : 'accessing' }
ChanelReport >> minimalPharoVersion [

	^ minimalPharoVersion
]

{ #category : 'accessing' }
ChanelReport >> minimalPharoVersion: anInteger [

	minimalPharoVersion := anInteger
]

{ #category : 'accessing' }
ChanelReport >> nameOfVariable: aVariable [

	^ aVariable definingClass name , '.' , aVariable name
]

{ #category : 'accessing' }
ChanelReport >> namesOfCleanersToCheckFor: aMethodChange [

	^ (cleanerReports select: [ :cleanerReport | cleanerReport changesToCheck anySatisfy: [ :change | change name = aMethodChange name ] ]) collect: [ :cleanerReport | cleanerReport cleaner name ]
]

{ #category : 'accessing' }
ChanelReport >> packages [

	^ packages
]

{ #category : 'accessing' }
ChanelReport >> packages: aCollectionOfPackages [

	packages := aCollectionOfPackages
]

{ #category : 'accessing' }
ChanelReport >> partialCollectionClasses [

	^ partialCollectionClasses
]

{ #category : 'accessing' }
ChanelReport >> reasonToCheckMessagesOnEmptinessIn: aMethodChange [

	| oldMessages newMessages |
	(partialCollectionClasses isEmpty or: [ aMethodChange isRemoval ]) ifTrue: [ ^ nil ].
	oldMessages := self messagesOnEmptinessSentIn: aMethodChange oldState.
	newMessages := self messagesOnEmptinessSentIn: aMethodChange newState.
	^ (newMessages anySatisfy: [ :selector | (newMessages occurrencesOf: selector) > (oldMessages occurrencesOf: selector) ])
		  ifTrue: [ 'the receiver can be an instance of a class that does not understand the new message' ]
		  ifFalse: [ nil ]
]

{ #category : 'running' }
ChanelReport >> run [

	startStates := currentStates := self methodStates.
	reachableClasses := self collectReachableClasses.
	partialCollectionClasses := self collectPartialCollectionClasses.
	cleanerReports := (Chanel sortCleaners: (ChanelAbstractCleaner defaultCleanersOfGroup: group)) collect: [ :cleaner | self runCleaner: cleaner ]
]

{ #category : 'running' }
ChanelReport >> runCleaner: aCleanerClass [

	| oldStates oldClassNames oldVariableNames changes failure |
	oldStates := currentStates.
	oldClassNames := self classNames.
	oldVariableNames := self variableNamesByClass.
	failure := self failureOf: aCleanerClass.
	currentStates := self methodStates.
	changes := self changesFrom: oldStates to: currentStates.
	changes do: [ :change | change reasonToCheck: (aCleanerClass reasonToCheck: change in: self) ].
	^ ChanelCleanerReport new
		  cleaner: aCleanerClass;
		  failure: failure;
		  changes: changes;
		  removedClassNames: (oldClassNames difference: self classNames);
		  removedVariableNames: (self variableNamesRemovedFrom: oldVariableNames);
		  yourself
]

{ #category : 'accessing' }
ChanelReport >> variableNamesByClass [
	"The variables of a trait are not included, because the classes using the trait have them too."

	| names |
	names := Dictionary new.
	packages do: [ :package |
			package definedClasses
				reject: #isTrait
				thenDo: [ :class |
						| slots |
						slots := {
							         class.
							         class class } flatCollect: [ :side | side slots select: [ :slot | slot definingClass == side ] ].
						names at: class name put: (slots , class classVariables collect: [ :variable | self nameOfVariable: variable ]) ] ].
	^ names
]

{ #category : 'accessing' }
ChanelReport >> variableNamesRemovedFrom: oldNamesByClass [
	"The variables of a renamed class are not removed."

	| newNamesByClass |
	newNamesByClass := self variableNamesByClass.
	^ ((newNamesByClass keys intersection: oldNamesByClass keys) flatCollect: [ :className | (oldNamesByClass at: className) difference: (newNamesByClass at: className) ]) asArray sorted
]

{ #category : 'running' }
ChanelReport >> writeFile [
	"Write the details of the changes in a file beside the image, because they can be too long for the report."

	(cleanerReports allSatisfy: [ :cleanerReport | cleanerReport changes isEmpty ]) ifTrue: [ ^ self ].
	file := FileLocator imageDirectory asFileReference / ('chanel-' , group , '.txt').
	file ensureDelete.
	file writeStreamDo: [ :stream | stream nextPutAll: self contentsOfFile ]
]
