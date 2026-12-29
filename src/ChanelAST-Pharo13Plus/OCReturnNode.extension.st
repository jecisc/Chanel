Extension { #name : 'OCReturnNode' }

{ #category : '*ChanelAST-Pharo13Plus' }
OCReturnNode >> canHaveUselessChildren [
	^ false
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCReturnNode >> inline [
	self replaceWith: self value
]
