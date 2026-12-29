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

	"We reset the old AST once we saved the new source code in order to avoid others to manipulate a wrong AST."
	ASTCache reset.
	^ self methodClass compile: newCode
]
