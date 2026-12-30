Extension { #name : 'OCMethodNode' }

{ #category : '*ChanelAST-Pharo13Plus' }
OCMethodNode >> allTemporaries [
	^ self allSequenceNodes flatCollect: #temporaries
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCMethodNode >> install [

	| newCode |
	('Updating: ' , self compiledMethod printString) record.
	newCode := self formattedCode.

	"We forget the old AST once we saved the new source code in order to avoid others to manipulate a wrong AST. The ASTs of the other methods are still right."
	ChanelAST astCacheClass default removeKey: self compiledMethod ifAbsent: [ ].
	^ self methodClass compile: newCode
]
