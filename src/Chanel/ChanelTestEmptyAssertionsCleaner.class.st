"
Description
--------------------

I am a cleaner replacing the invocation of #assert: with #isEmpty or #isNotEmpty by #assertEmpty: or #denyEmpty: in Pharo >= 8. 

The reason is that it gives better logs in case of failure.
"
Class {
	#name : 'ChanelTestEmptyAssertionsCleaner',
	#superclass : 'ChanelMethodRewriterCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'reporting' }
ChanelTestEmptyAssertionsCleaner class >> describeWorkLeftIn: aReport on: aStream [

	(aReport hasChangesToCheckFrom: { self }) ifTrue: [ aReport describeClassesImplementing: #isEmpty withoutUnderstanding: #isNotEmpty on: aStream ]
]

{ #category : 'accessing' }
ChanelTestEmptyAssertionsCleaner class >> group [

	^ #tests
]

{ #category : 'testing' }
ChanelTestEmptyAssertionsCleaner class >> isAvailableForPharo: anInteger [
	^ anInteger >= 8
]

{ #category : 'reporting' }
ChanelTestEmptyAssertionsCleaner class >> reasonToCheck: aMethodChange in: aReport [
	"Before Pharo 12, `denyEmpty:` sends `isNotEmpty` to the collection, and not `isEmpty`."

	| hasDenyIsEmpty |
	aReport minimalPharoVersion >= 12 ifTrue: [ ^ nil ].
	hasDenyIsEmpty := aMethodChange oldState messages anySatisfy: [ :message | message selector = #deny: and: [ message arguments first isMessage and: [ message arguments first selector = #isEmpty ] ] ].
	^ (hasDenyIsEmpty and: [ (aReport classesImplementing: #isEmpty withoutUnderstanding: #isNotEmpty) isNotEmpty ])
		  ifTrue: [ 'the receiver can be an instance of a class that does not understand the new message' ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
ChanelTestEmptyAssertionsCleaner class >> requirements [
	^ { ChanelMethodAliasesCleaner . ChanelRemoveUnecesaryNotCleaner }
]

{ #category : 'cleaning' }
ChanelTestEmptyAssertionsCleaner >> rewriter [
	^ ChanelAST parseTreeRewriterClass new
		replace: '`@receiver assert: `@arg isEmpty' with: '`@receiver assertEmpty: `@arg';
		replace: '`@receiver deny: `@arg isEmpty' with: '`@receiver denyEmpty: `@arg';
		replace: '`@receiver assert: `@arg isNotEmpty' with: '`@receiver denyEmpty: `@arg';
		replace: '`@receiver deny: `@arg isNotEmpty' with: '`@receiver assertEmpty: `@arg';
		yourself
]

{ #category : 'cleaning' }
ChanelTestEmptyAssertionsCleaner >> scope [

	^ self configuration localMethodsOfTestCases
]
