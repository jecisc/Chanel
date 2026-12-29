Extension { #name : 'RBBlockNode' }

{ #category : '*ChanelAST-Pharo9To12' }
RBBlockNode >> inlineLastStatement [
	self statements last inline
]

{ #category : '*ChanelAST-Pharo9To12' }
RBBlockNode >> lastAssignmentVariable [
	"We know that the last statement is an assignment. We want to return its value."

	^ self statements last variable
]

{ #category : '*ChanelAST-Pharo9To12' }
RBBlockNode >> lastStatementIsAssignment [
	^ self statements ifEmpty: [ false ] ifNotEmpty: [ :s | s last isAssignment ]
]

{ #category : '*ChanelAST-Pharo9To12' }
RBBlockNode >> lastStatementIsReturn [
	^ self statements ifEmpty: [ false ] ifNotEmpty: [ :s | s last isReturn ]
]
