"
I replace two messages on a collection by one message that does both, such as `(x select: aBlock) size` by `x count: aBlock`. The code does not build an intermediate collection anymore.

I only do replacements that return the same result:

- `(x collect: aBlock) asArray` and `asOrderedCollection` stay as they are, because a set removes the duplicates in `#collect:` but not in `#collect:as:`.
- `(x select: aBlock) do: anotherBlock` stays as it is, because `#select:thenDo:` evaluates the second block during the iteration, and this block can change the collection.
- A message to `super` stays as it is, because the superclass can implement the new message with a method that the class overrides.

`#noneSatisfy:` and `#anySatisfy:` are always to check in the report, because `#detect:ifNone:` can find `nil` in the collection.
"
Class {
	#name : 'ChanelFusedMessagesCleaner',
	#superclass : 'ChanelMethodRewriterCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'reporting' }
ChanelFusedMessagesCleaner class >> describeWorkLeftIn: aReport on: aStream [

	(aReport hasChangesToCheckFrom: { self }) ifFalse: [ ^ self ].
	self fusedSelectors keys asArray sorted do: [ :selector |
			(self partialCollectionClassesFor: selector in: aReport) ifNotEmpty: [ :classes |
					aStream << 'Classes that understand ' << (self fusedSelectors at: selector) << ' but not ' << selector << ': ' << (', ' join: (classes collect: #name) asArray sorted).
					aStream lf ] ]
]

{ #category : 'accessing' }
ChanelFusedMessagesCleaner class >> fusedSelectors [
	"Return the selectors that I introduce, each one with the selector it replaces."

	^ {
		  (#collect:as: -> #collect:).
		  (#count: -> #select:).
		  (#noneSatisfy: -> #detect:ifNone:).
		  (#anySatisfy: -> #detect:ifNone:) } asDictionary
]

{ #category : 'reporting' }
ChanelFusedMessagesCleaner class >> fusedSelectorsIntroducedBy: aMethodChange [

	| oldMessages newMessages |
	oldMessages := aMethodChange oldState messages.
	newMessages := aMethodChange newState messages.
	^ self fusedSelectors keys select: [ :selector | (newMessages count: [ :message | message selector = selector ]) > (oldMessages count: [ :message | message selector = selector ]) ]
]

{ #category : 'accessing' }
ChanelFusedMessagesCleaner class >> group [

	^ #expressions
]

{ #category : 'reporting' }
ChanelFusedMessagesCleaner class >> partialCollectionClassesFor: aSelector in: aReport [
	"Return the reachable classes that implement the message I replace, but do not understand the one I introduce."

	^ aReport classesImplementing: (self fusedSelectors at: aSelector) withoutUnderstanding: aSelector
]

{ #category : 'reporting' }
ChanelFusedMessagesCleaner class >> reasonToCheck: aMethodChange in: aReport [

	| selectors |
	selectors := self fusedSelectorsIntroducedBy: aMethodChange.
	(selectors anySatisfy: [ :selector | (self partialCollectionClassesFor: selector in: aReport) isNotEmpty ]) ifTrue: [
		^ 'the receiver can be an instance of a class that does not understand the new message' ].
	^ (selectors includesAny: #( noneSatisfy: anySatisfy: ))
		  ifTrue: [ 'the collection can contain nil' ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
ChanelFusedMessagesCleaner class >> requirements [

	^ {
		  ChanelMethodAliasesCleaner.
		  ChanelNilEqualitySimplifierCleaner.
		  ChanelRemoveUnecesaryNotCleaner }
]

{ #category : 'testing' }
ChanelFusedMessagesCleaner >> canReplace: aMessageNode [
	"In a cascade, the other messages would get another receiver. The receiver of the node is the message I remove."

	| receiver |
	aMessageNode parent isCascade ifTrue: [ ^ false ].
	receiver := aMessageNode receiver receiver.
	^ (receiver isVariable and: [ receiver name = 'super' ]) not
]

{ #category : 'cleaning' }
ChanelFusedMessagesCleaner >> rewriter [

	| rewriter |
	rewriter := ChanelAST parseTreeRewriterClass new.
	{
		('(``@receiver collect: ``@block) asSet' -> '``@receiver collect: ``@block as: Set').
		('(``@receiver select: ``@block) size' -> '``@receiver count: ``@block').
		('(``@receiver detect: ``@block ifNone: [ nil ]) isNil' -> '``@receiver noneSatisfy: ``@block').
		('(``@receiver detect: ``@block ifNone: [ nil ]) isNotNil' -> '``@receiver anySatisfy: ``@block') } do: [ :replacement |
		rewriter replace: replacement key with: replacement value when: [ :node | self canReplace: node ] ].
	^ rewriter
]
