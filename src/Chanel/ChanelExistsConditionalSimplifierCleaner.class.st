"
Description
--------------------

I am a cleaner simplifying conditionals related to the existence of files, such as `file exists ifTrue: [ file delete ]` that becomes `file ifExists: [ file delete ]`.

I replace a conditional with only one branch if nobody uses its value, because this value is nil when the branch is not executed, and the one of my replacement is the file.
"
Class {
	#name : 'ChanelExistsConditionalSimplifierCleaner',
	#superclass : 'ChanelMethodRewriterCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'reporting' }
ChanelExistsConditionalSimplifierCleaner class >> classesWithoutConditionalsIn: aReport [
	"Return the reachable classes that implement #exists, but do not understand all the messages I introduce."

	^ (#( ifExists: ifAbsent: ifExists:ifAbsent: ) flatCollect: [ :selector | (aReport classesImplementing: #exists withoutUnderstanding: selector) asArray ]) asSet
]

{ #category : 'reporting' }
ChanelExistsConditionalSimplifierCleaner class >> describeWorkLeftIn: aReport on: aStream [

	(aReport hasChangesToCheckFrom: { self }) ifFalse: [ ^ self ].
	(self classesWithoutConditionalsIn: aReport) ifNotEmpty: [ :classes |
			aStream << 'Classes that understand exists but not ifExists:, ifAbsent: or ifExists:ifAbsent:: ' << (', ' join: (classes collect: #name) asArray sorted).
			aStream lf ]
]

{ #category : 'accessing' }
ChanelExistsConditionalSimplifierCleaner class >> group [

	^ #expressions
]

{ #category : 'reporting' }
ChanelExistsConditionalSimplifierCleaner class >> reasonToCheck: aMethodChange in: aReport [

	^ (self classesWithoutConditionalsIn: aReport)
		  ifEmpty: [ nil ]
		  ifNotEmpty: [ 'the receiver can be an instance of a class that does not understand the new message' ]
]

{ #category : 'accessing' }
ChanelExistsConditionalSimplifierCleaner class >> requirements [

	^ { ChanelRemoveUnecesaryNotCleaner }
]

{ #category : 'testing' }
ChanelExistsConditionalSimplifierCleaner >> hasOnlyBlocks: aMessageNode [
	"The files send #cull: to the arguments, but the booleans accept any object."

	^ aMessageNode arguments allSatisfy: #isBlock
]

{ #category : 'cleaning' }
ChanelExistsConditionalSimplifierCleaner >> rewriter [
	"With one branch, the conditional returns nil if the branch is not executed, but its replacement returns the receiver. Thus, I replace it only if nobody uses its value."

	^ ChanelAST parseTreeRewriterClass new
		  replace: '`@receiver exists ifTrue: `@arg' with: '`@receiver ifExists: `@arg' when: [ :node | (self hasOnlyBlocks: node) and: [ (self isValueUsed: node) not ] ];
		  replace: '`@receiver exists ifFalse: `@arg' with: '`@receiver ifAbsent: `@arg' when: [ :node | (self hasOnlyBlocks: node) and: [ (self isValueUsed: node) not ] ];
		  replace: '`@receiver exists ifTrue: `@arg ifFalse: `@arg2' with: '`@receiver ifExists: `@arg ifAbsent: `@arg2' when: [ :node | self hasOnlyBlocks: node ];
		  replace: '`@receiver exists ifFalse: `@arg ifTrue: `@arg2' with: '`@receiver ifExists: `@arg2 ifAbsent: `@arg' when: [ :node | self hasOnlyBlocks: node ];
		  yourself
]
