Extension { #name : 'OCBlockNode' }

{ #category : '*Chanel' }
OCBlockNode >> inlineLastStatement [
	self statements last inline
]

{ #category : '*Chanel' }
OCBlockNode >> lastAssignmentVariable [
	"We know that the last statement is an assignment. We want to return its value."

	^ self statements last variable
]

{ #category : '*Chanel' }
OCBlockNode >> lastStatementIsAssignment [
	^ self statements ifEmpty: [ false ] ifNotEmpty: [ :s | s last isAssignment ]
]

{ #category : '*Chanel' }
OCBlockNode >> lastStatementIsReturn [
	^ self statements ifEmpty: [ false ] ifNotEmpty: [ :s | s last isReturn ]
]
