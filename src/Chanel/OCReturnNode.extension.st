Extension { #name : 'OCReturnNode' }

{ #category : '*Chanel' }
OCReturnNode >> canHaveUselessChildren [
	^ false
]

{ #category : '*Chanel' }
OCReturnNode >> inline [
	self replaceWith: self value
]
