Extension { #name : 'RBAssignmentNode' }

{ #category : '*ChanelAST-Pharo9To12' }
RBAssignmentNode >> canHaveUselessChildren [
	^ false
]

{ #category : '*ChanelAST-Pharo9To12' }
RBAssignmentNode >> inline [
	self replaceWith: self value
]

{ #category : '*ChanelAST-Pharo9To12' }
RBAssignmentNode >> removeAssignations [
	"In case the assignation is in an assignation, we want to remove the parent aswel."

	self parent isAssignment
		ifTrue: [ self parent removeAssignations ]
		ifFalse: [ self removeFromTree ]
]
