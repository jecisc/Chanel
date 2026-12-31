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

{ #category : 'testing' }
ChanelMethodState >> hasComment [

	^ sourceCode includes: $"
]

{ #category : 'comparing' }
ChanelMethodState >> hasSameCodeAs: aMethodState [

	^ sourceCode = aMethodState sourceCode and: [ protocolName = aMethodState protocolName ]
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
