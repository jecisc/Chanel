"
I give the classes of the AST that Chanel uses. Their prefix is RB up to Pharo 12 and OC since Pharo 13, so I exist in one package for each prefix.
"
Class {
	#name : 'ChanelAST',
	#superclass : 'Object',
	#category : 'ChanelAST-Pharo13Plus-Core',
	#package : 'ChanelAST-Pharo13Plus',
	#tag : 'Core'
}

{ #category : 'accessing' }
ChanelAST class >> astCacheClass [

	^ OCASTCache
]

{ #category : 'accessing' }
ChanelAST class >> messageNodeClass [
	^ OCMessageNode
]

{ #category : 'accessing' }
ChanelAST class >> parseMethod: aString [
	"Return the AST of the source code of a method, or nil when its syntax is not valid."

	^ OCParser parseMethod: aString onError: [ :message :position | ^ nil ]
]

{ #category : 'accessing' }
ChanelAST class >> parseTreeRewriterClass [
	^ OCParseTreeRewriter
]

{ #category : 'accessing' }
ChanelAST class >> parseTreeSearcherClass [
	^ OCParseTreeSearcher
]

{ #category : 'accessing' }
ChanelAST class >> programNodeClass [
	^ OCProgramNode
]

{ #category : 'accessing' }
ChanelAST class >> simpleFormatterClass [
	^ OCSimpleFormatter
]
