"
Description
--------------------

I am a cleaner simplifying conditionals related to emptyness of collections.

I replace a conditional with only one branch by #ifEmpty: or #ifNotEmpty: if nobody uses its value, because this value is nil when the branch is not executed, and the one of my replacement is the collection.
"
Class {
	#name : 'ChanelEmptyConditionalSimplifierCleaner',
	#superclass : 'ChanelMethodRewriterCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'reporting' }
ChanelEmptyConditionalSimplifierCleaner class >> describeWorkLeftIn: aReport on: aStream [

	(aReport hasChangesToCheckFrom: {
			 self.
			 ChanelMethodAliasesCleaner }) ifFalse: [ ^ self ].
	aReport partialCollectionClasses ifNotEmpty: [ :classes |
			aStream << 'Classes that do not understand all of ' << (', ' join: aReport messagesOnEmptiness) << ': ' << (', ' join: (classes collect: #name) asArray sorted).
			aStream lf ]
]

{ #category : 'accessing' }
ChanelEmptyConditionalSimplifierCleaner class >> group [

	^ #expressions
]

{ #category : 'reporting' }
ChanelEmptyConditionalSimplifierCleaner class >> reasonToCheck: aMethodChange in: aReport [

	^ aReport reasonToCheckMessagesOnEmptinessIn: aMethodChange
]

{ #category : 'accessing' }
ChanelEmptyConditionalSimplifierCleaner class >> requirements [
	^ { ChanelMethodAliasesCleaner . ChanelRemoveUnecesaryNotCleaner }
]

{ #category : 'cleaning' }
ChanelEmptyConditionalSimplifierCleaner >> rewriter [
	"With one branch, the conditional returns nil if the branch is not executed, but its replacement returns the receiver. Thus, we replace it only if nobody uses its value."

	^ ChanelAST parseTreeRewriterClass new
		  replace: '`@receiver ifEmpty: [ true ] ifNotEmpty: [ false ]' with: '`@receiver isEmpty';
		  replace: '`@receiver ifEmpty: [ false ] ifNotEmpty: [ true ]' with: '`@receiver isNotEmpty';
		  replace: '`@receiver ifNotEmpty: [ false ] ifEmpty: [ true ]' with: '`@receiver isEmpty';
		  replace: '`@receiver ifNotEmpty: [ true ] ifEmpty: [ false ]' with: '`@receiver isNotEmpty';
		  replace: '`@receiver isEmpty ifTrue: [ true ] ifFalse: [ false ]' with: '`@receiver isEmpty';
		  replace: '`@receiver isEmpty ifTrue: [ false ] ifFalse: [ true ]' with: '`@receiver isNotEmpty';
		  replace: '`@receiver isEmpty ifFalse: [ false ] ifTrue: [ true ]' with: '`@receiver isEmpty';
		  replace: '`@receiver isEmpty ifFalse: [ true ] ifTrue: [ false ]' with: '`@receiver isNotEmpty';
		  replace: '`@receiver isNotEmpty ifTrue: [ true ] ifFalse: [ false ]' with: '`@receiver isNotEmpty';
		  replace: '`@receiver isNotEmpty ifTrue: [ false ] ifFalse: [ true ]' with: '`@receiver isEmpty';
		  replace: '`@receiver isNotEmpty ifFalse: [ false ] ifTrue: [ true ]' with: '`@receiver isNotEmpty';
		  replace: '`@receiver isNotEmpty ifFalse: [ true ] ifTrue: [ false ]' with: '`@receiver isEmpty';
		  replace: '`@receiver isEmpty ifTrue: `@arg' with: '`@receiver ifEmpty: `@arg' when: [ :node | (self isValueUsed: node) not ];
		  replace: '`@receiver isEmpty ifFalse: `@arg' with: '`@receiver ifNotEmpty: `@arg' when: [ :node | (self isValueUsed: node) not ];
		  replace: '`@receiver isEmpty ifTrue: `@arg ifFalse: `@arg2' with: '`@receiver ifEmpty: `@arg ifNotEmpty: `@arg2';
		  replace: '`@receiver isEmpty ifFalse: `@arg ifTrue: `@arg2' with: '`@receiver ifEmpty: `@arg2 ifNotEmpty: `@arg';
		  replace: '`@receiver isNotEmpty ifTrue: `@arg' with: '`@receiver ifNotEmpty: `@arg' when: [ :node | (self isValueUsed: node) not ];
		  replace: '`@receiver isNotEmpty ifFalse: `@arg' with: '`@receiver ifEmpty: `@arg' when: [ :node | (self isValueUsed: node) not ];
		  replace: '`@receiver isNotEmpty ifTrue: `@arg ifFalse: `@arg2' with: '`@receiver ifEmpty: `@arg2 ifNotEmpty: `@arg';
		  replace: '`@receiver isNotEmpty ifFalse: `@arg ifTrue: `@arg2' with: '`@receiver ifEmpty: `@arg ifNotEmpty: `@arg2';
		  yourself
]
