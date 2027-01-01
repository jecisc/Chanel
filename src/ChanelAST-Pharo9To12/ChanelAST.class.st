"
I give the classes of the AST that Chanel uses. Their prefix is RB up to Pharo 12 and OC since Pharo 13, so I exist in one package for each prefix.
"
Class {
	#name : 'ChanelAST',
	#superclass : 'Object',
	#category : 'ChanelAST-Pharo9To12',
	#package : 'ChanelAST-Pharo9To12'
}

{ #category : 'accessing' }
ChanelAST class >> astCacheClass [

	^ ASTCache
]

{ #category : 'accessing' }
ChanelAST class >> messageNodeClass [
	^ RBMessageNode
]

{ #category : 'accessing' }
ChanelAST class >> parseMethod: aString [
	"Return the AST of the source code of a method, or nil when its syntax is not valid."

	^ RBParser parseMethod: aString onError: [ :message :position | ^ nil ]
]

{ #category : 'accessing' }
ChanelAST class >> parseTreeRewriterClass [
	^ RBParseTreeRewriter
]

{ #category : 'accessing' }
ChanelAST class >> parseTreeSearcherClass [
	^ RBParseTreeSearcher
]

{ #category : 'accessing' }
ChanelAST class >> programNodeClass [
	^ RBProgramNode
]

{ #category : 'accessing' }
ChanelAST class >> simpleFormatterClass [
	^ RBSimpleFormatter
]
