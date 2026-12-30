"
I hold the changes that one cleaner made during a `ChanelReport`, and I write them in its text.

## Variables

### Instance variables

- **cleaner** (`Class`): the subclass of `ChanelAbstractCleaner` that ran.
- **changes** (`Collection of ChanelMethodChange`): the methods it changed or removed, sorted by name.
- **removedClassNames** (`Collection of Symbol`): the names of the classes that do not exist anymore because the cleaner renamed them.
"
Class {
	#name : 'ChanelCleanerReport',
	#superclass : 'Object',
	#instVars : [
		'cleaner',
		'changes',
		'removedClassNames'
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
	changes ifEmpty: [ ^ self ].
	aStream << cleaner name << ': ' << changes size printString << ' changed'.
	aStream lf.
	cleaner describe: self on: aStream.
	changesByReason := self changesToCheck groupedBy: #reasonToCheck.
	changesByReason keys sorted do: [ :reason |
			| changesToCheck |
			changesToCheck := changesByReason at: reason.
			aStream << '	CHECK ' << changesToCheck size printString << ', ' << reason << ': ' << (', ' join: (changesToCheck collect: #name)).
			aStream lf ]
]

{ #category : 'initialization' }
ChanelCleanerReport >> initialize [

	super initialize.
	changes := #(  ).
	removedClassNames := #(  )
]

{ #category : 'accessing' }
ChanelCleanerReport >> removedClassNames [

	^ removedClassNames
]

{ #category : 'accessing' }
ChanelCleanerReport >> removedClassNames: aCollectionOfNames [

	removedClassNames := aCollectionOfNames
]
