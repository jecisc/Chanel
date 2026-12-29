Extension { #name : 'OCAssignmentNode' }

{ #category : '*ChanelAST-Pharo13Plus' }
OCAssignmentNode >> canHaveUselessChildren [
	^ false
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCAssignmentNode >> inline [
	self replaceWith: self value
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCAssignmentNode >> removeAssignations [
	"In case the assignation is in an assignation, we want to remove the parent aswel."

	self parent isAssignment
		ifTrue: [ self parent removeAssignations ]
		ifFalse: [ self removeFromTree ]
]
