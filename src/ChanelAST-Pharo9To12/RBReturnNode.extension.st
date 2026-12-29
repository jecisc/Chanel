Extension { #name : 'RBReturnNode' }

{ #category : '*ChanelAST-Pharo9To12' }
RBReturnNode >> canHaveUselessChildren [
	^ false
]

{ #category : '*ChanelAST-Pharo9To12' }
RBReturnNode >> inline [
	self replaceWith: self value
]
