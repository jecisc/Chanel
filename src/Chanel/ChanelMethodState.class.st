"
I keep the source code and the protocol that a method has when I am created.

I am needed because a compiled method answers its current protocol, and because the cleaners modify its AST.

## Variables

### Instance variables

- **method** (`CompiledMethod`): the method I describe. It may not be installed in its class anymore.
- **sourceCode** (`String`): its source code when I was created.
- **protocolName** (`Symbol`): the name of its protocol when I was created.
"
Class {
	#name : 'ChanelMethodState',
	#superclass : 'Object',
	#instVars : [
		'method',
		'sourceCode',
		'protocolName'
	],
	#category : 'Chanel-Report',
	#package : 'Chanel',
	#tag : 'Report'
}

{ #category : 'instance creation' }
ChanelMethodState class >> on: aCompiledMethod [

	^ self new
		  method: aCompiledMethod;
		  yourself
]

{ #category : 'accessing' }
ChanelMethodState >> ast [
	"I do not use the AST of the method because the cleaners modify it."

	^ self methodClass compiler
		  source: sourceCode;
		  parse
]

{ #category : 'accessing' }
ChanelMethodState >> comments [
	"Return the text of the comments, in which a difference of white spaces does not matter."

	^ self ast allComments collect: [ :comment | ' ' join: comment contents substrings ]
]

{ #category : 'testing' }
ChanelMethodState >> hasCommentToKeep [
	"I am useful once my method is removed from its class. Return true if it had a comment that is neither in the method that replaces it nor commented-out code."

	| comments |
	comments := self comments reject: [ :comment | self isCommentedOutCode: comment ].
	comments ifEmpty: [ ^ false ].
	^ (self methodClass lookupSelector: method selector)
		  ifNil: [ true ]
		  ifNotNil: [ :replacement | ((ChanelMethodState on: replacement) comments includesAll: comments) not ]
]

{ #category : 'comparing' }
ChanelMethodState >> hasSameCodeAs: aMethodState [

	^ sourceCode = aMethodState sourceCode and: [ protocolName = aMethodState protocolName ]
]

{ #category : 'testing' }
ChanelMethodState >> isCommentedOutCode: aString [
	"A text such as 'Do nothing' is also valid code. This is why the variables have to exist, except when there is an assignment because a text has none."

	| node knownNames |
	node := ChanelAST parseMethod: 'commentedOutCode ' , aString.
	node ifNil: [ ^ false ].
	node assignmentNodes ifNotEmpty: [ ^ true ].
	knownNames := node allDefinedVariables , self ast allDefinedVariables.
	^ node hasMessages and: [ (node allChildren select: #isVariable) allSatisfy: [ :variable | (knownNames includes: variable name) or: [ (self methodClass lookupVar: variable name) isNotNil ] ] ]
]

{ #category : 'accessing' }
ChanelMethodState >> messages [

	^ self ast allChildren select: #isMessage
]

{ #category : 'accessing' }
ChanelMethodState >> messagesWithUnusedAnswer [
	"The last message of a block is included, although the answer of the block can be used."

	^ self ast allChildren select: [ :node | (node isMessage or: [ node isCascade ]) and: [ node parent isSequence ] ]
]

{ #category : 'accessing' }
ChanelMethodState >> method [

	^ method
]

{ #category : 'accessing' }
ChanelMethodState >> method: aCompiledMethod [

	method := aCompiledMethod.
	sourceCode := aCompiledMethod sourceCode.
	protocolName := aCompiledMethod protocolName
]

{ #category : 'accessing' }
ChanelMethodState >> methodClass [

	^ method methodClass
]

{ #category : 'accessing' }
ChanelMethodState >> overriddenMethod [

	^ self methodClass superclass ifNotNil: [ :superclass | superclass lookupSelector: method selector ]
]

{ #category : 'accessing' }
ChanelMethodState >> protocolName [

	^ protocolName
]

{ #category : 'accessing' }
ChanelMethodState >> sourceCode [

	^ sourceCode
]
