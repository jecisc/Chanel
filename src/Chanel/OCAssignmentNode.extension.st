Extension { #name : 'OCAssignmentNode' }

{ #category : '*Chanel' }
OCAssignmentNode >> canHaveUselessChildren [
	^ false
]

{ #category : '*Chanel' }
OCAssignmentNode >> inline [
	self replaceWith: self value
]

{ #category : '*Chanel' }
OCAssignmentNode >> removeAssignations [
	"In case the assignation is in an assignation, we want to remove the parent aswel."

	self parent isAssignment
		ifTrue: [ self parent removeAssignations ]
		ifFalse: [ self removeFromTree ]
]
