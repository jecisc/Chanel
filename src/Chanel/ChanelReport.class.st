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
- **partialCollectionClasses** (`Set of Class`): the classes of the packages that check emptiness, but do not understand all the messages that the cleaners can introduce.
- **file** (`FileReference`): the file with the changes to check. It is `nil` when there is nothing to check, or when the file was not written.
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
		'file'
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
	"Return the classes of the packages that implement the first message but do not understand the second one."

	^ (startStates values
		   select: [ :state | state method selector = aSelector and: [ (state methodClass canUnderstand: anotherSelector) not ] ]
		   thenCollect: #methodClass) asSet
]

{ #category : 'printing' }
ChanelReport >> contents [
	"Return the text to read after the cleaning: the changes of each cleaner, the ones to check, and what the cleaners cannot decide."

	^ String streamContents: [ :stream |
			  (cleanerReports anySatisfy: #hasChanges) ifFalse: [
					  stream << 'Nothing to change'.
					  stream lf ].
			  cleanerReports do: [ :cleanerReport | cleanerReport contentsOn: stream ].
			  cleanerReports do: [ :cleanerReport | cleanerReport cleaner describeWorkLeftIn: self on: stream ].
			  file ifNotNil: [
					  stream << 'Old and new code of the changes to check: ' << file fullName.
					  stream lf ] ]
]

{ #category : 'printing' }
ChanelReport >> contentsOfChangesToCheck [

	^ String streamContents: [ :stream |
			  self changesToCheck do: [ :change |
					  stream << '## ' << change name << ' - ' << (', ' join: (self namesOfCleanersToCheckFor: change)).
					  stream lf.
					  stream << change oldState sourceCode withUnixLineEndings.
					  stream lf.
					  stream << '--- becomes'.
					  stream lf.
					  stream << (change isRemoval
						   ifTrue: [ 'REMOVED' ]
						   ifFalse: [ change newState sourceCode withUnixLineEndings ]).
					  stream
						  lf;
						  lf ] ]
]

{ #category : 'accessing' }
ChanelReport >> currentStates [

	^ currentStates
]

{ #category : 'accessing' }
ChanelReport >> file [
	"Return the file with the changes to check, or nil if there is none."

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

	| selectors |
	selectors := aMethodState messages collect: #selector as: Set.
	(selectors includes: #ifEmpty:ifNotEmpty:) ifTrue: [ selectors add: #ifEmpty: ].
	^ selectors select: [ :selector | self messagesOnEmptiness includes: selector ]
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
ChanelReport >> partialCollectionClassesIn: aCollectionOfMethodStates [
	"Return the classes of the packages that implement a check on emptiness without understanding all the messages the cleaners can introduce."

	| classes |
	classes := (aCollectionOfMethodStates
		            select: [ :state | #( isEmpty isNotEmpty notEmpty ) includes: state method selector ]
		            thenCollect: #methodClass) asSet.
	^ classes reject: [ :class | self messagesOnEmptiness allSatisfy: [ :selector | class canUnderstand: selector ] ]
]

{ #category : 'accessing' }
ChanelReport >> reasonToCheckMessagesOnEmptinessIn: aMethodChange [

	(partialCollectionClasses isEmpty or: [ aMethodChange isRemoval ]) ifTrue: [ ^ nil ].
	^ ((self messagesOnEmptinessSentIn: aMethodChange newState) difference: (self messagesOnEmptinessSentIn: aMethodChange oldState))
		  ifEmpty: [ nil ]
		  ifNotEmpty: [ 'the receiver can be an instance of a class that does not understand the new message' ]
]

{ #category : 'running' }
ChanelReport >> run [

	startStates := currentStates := self methodStates.
	partialCollectionClasses := self partialCollectionClassesIn: startStates values.
	cleanerReports := (Chanel sortCleaners: (ChanelAbstractCleaner defaultCleanersOfGroup: group)) collect: [ :cleaner | self runCleaner: cleaner ]
]

{ #category : 'running' }
ChanelReport >> runCleaner: aCleanerClass [

	| oldStates oldClassNames oldVariableNames changes |
	oldStates := currentStates.
	oldClassNames := self classNames.
	oldVariableNames := self variableNamesByClass.
	Chanel perfume: packages using: { aCleanerClass } forPharo: minimalPharoVersion.
	currentStates := self methodStates.
	changes := self changesFrom: oldStates to: currentStates.
	changes do: [ :change | change reasonToCheck: (aCleanerClass reasonToCheck: change in: self) ].
	^ ChanelCleanerReport new
		  cleaner: aCleanerClass;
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
ChanelReport >> writeChangesToCheck [
	"Write the changes to check in a file beside the image, because their code can be too long for the report."

	self changesToCheck ifEmpty: [ ^ self ].
	file := FileLocator imageDirectory asFileReference / ('chanel-' , group , '.txt').
	file ensureDelete.
	file writeStreamDo: [ :stream | stream nextPutAll: self contentsOfChangesToCheck ]
]
