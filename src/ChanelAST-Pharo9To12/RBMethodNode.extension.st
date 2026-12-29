Extension { #name : 'RBMethodNode' }

{ #category : '*ChanelAST-Pharo9To12' }
RBMethodNode >> allTemporaries [
	^ self allSequenceNodes flatCollect: #temporaries
]

{ #category : '*ChanelAST-Pharo9To12' }
RBMethodNode >> install [

	| newCode |
	('Updating: ' , self compiledMethod printString) record.
	newCode := self formattedCode.

	"We reset the old AST once we saved the new source code in order to avoid others to manipulate a wrong AST."
	ASTCache reset.
	^ self methodClass compile: newCode
]
