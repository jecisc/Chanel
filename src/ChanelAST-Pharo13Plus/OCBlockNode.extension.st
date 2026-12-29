Extension { #name : 'OCBlockNode' }

{ #category : '*ChanelAST-Pharo13Plus' }
OCBlockNode >> inlineLastStatement [
	self statements last inline
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCBlockNode >> lastAssignmentVariable [
	"We know that the last statement is an assignment. We want to return its value."

	^ self statements last variable
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCBlockNode >> lastStatementIsAssignment [
	^ self statements ifEmpty: [ false ] ifNotEmpty: [ :s | s last isAssignment ]
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCBlockNode >> lastStatementIsReturn [
	^ self statements ifEmpty: [ false ] ifNotEmpty: [ :s | s last isReturn ]
]
