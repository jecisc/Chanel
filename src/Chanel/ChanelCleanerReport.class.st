"
I hold the changes that one cleaner made during a `ChanelReport`, and I write them in its text.

## Variables

### Instance variables

- **cleaner** (`Class`): the subclass of `ChanelAbstractCleaner` that ran.
- **changes** (`Collection of ChanelMethodChange`): the methods it changed or removed, sorted by name.
- **removedClassNames** (`Collection of Symbol`): the names of the classes that do not exist anymore because the cleaner renamed them.
- **removedVariableNames** (`Collection of String`): the variables it removed, such as `Chanel.packages`.
- **failure** (`String`): the description of the error that stopped the cleaner. It is `nil` when it did not fail.
"
Class {
	#name : 'ChanelCleanerReport',
	#superclass : 'Object',
	#instVars : [
		'cleaner',
		'changes',
		'removedClassNames',
		'removedVariableNames',
		'failure'
	],
	#category : 'Chanel-Report',
	#package : 'Chanel',
	#tag : 'Report'
}

{ #category : 'accessing' }
ChanelCleanerReport >> changes [

	^ changes
]

{ #category : 'accessing' }
ChanelCleanerReport >> changes: aCollectionOfMethodChanges [

	changes := aCollectionOfMethodChanges
]

{ #category : 'accessing' }
ChanelCleanerReport >> changesToCheck [

	^ changes select: #needsCheck
]

{ #category : 'accessing' }
ChanelCleanerReport >> cleaner [

	^ cleaner
]

{ #category : 'accessing' }
ChanelCleanerReport >> cleaner: aCleanerClass [

	cleaner := aCleanerClass
]

{ #category : 'printing' }
ChanelCleanerReport >> contentsOn: aStream [

	| changesByReason |
	self hasFailed ifTrue: [
			aStream << cleaner name << ' FAILED: ' << failure.
			aStream lf ].
	self hasChanges ifFalse: [ ^ self ].
	aStream << cleaner name << ': ' << self numberOfChanges printString << ' changed'.
	aStream lf.
	cleaner describe: self on: aStream.
	changesByReason := self changesToCheck groupedBy: #reasonToCheck.
	changesByReason keys sorted do: [ :reason |
			| changesToCheck |
			changesToCheck := changesByReason at: reason.
			aStream << '	CHECK ' << changesToCheck size printString << ', ' << reason << ': ' << (', ' join: (changesToCheck collect: #name)).
			aStream lf ]
]

{ #category : 'accessing' }
ChanelCleanerReport >> failure [

	^ failure
]

{ #category : 'accessing' }
ChanelCleanerReport >> failure: aString [

	failure := aString
]

{ #category : 'testing' }
ChanelCleanerReport >> hasChanges [

	^ self numberOfChanges > 0
]

{ #category : 'testing' }
ChanelCleanerReport >> hasFailed [

	^ failure isNotNil
]

{ #category : 'initialization' }
ChanelCleanerReport >> initialize [

	super initialize.
	changes := #(  ).
	removedClassNames := #(  ).
	removedVariableNames := #(  )
]

{ #category : 'testing' }
ChanelCleanerReport >> isEmpty [

	^ self hasFailed not and: [ self hasChanges not ]
]

{ #category : 'accessing' }
ChanelCleanerReport >> numberOfChanges [

	^ changes size + removedVariableNames size
]

{ #category : 'accessing' }
ChanelCleanerReport >> removedClassNames [

	^ removedClassNames
]

{ #category : 'accessing' }
ChanelCleanerReport >> removedClassNames: aCollectionOfNames [

	removedClassNames := aCollectionOfNames
]

{ #category : 'accessing' }
ChanelCleanerReport >> removedVariableNames [

	^ removedVariableNames
]

{ #category : 'accessing' }
ChanelCleanerReport >> removedVariableNames: aCollectionOfNames [

	removedVariableNames := aCollectionOfNames
]
