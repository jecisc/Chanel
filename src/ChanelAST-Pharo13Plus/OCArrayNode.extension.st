Extension { #name : 'OCArrayNode' }

{ #category : '*ChanelAST-Pharo13Plus' }
OCArrayNode >> canBeUselessNode [
	^ true
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCArrayNode >> canHaveUselessChildren [
	^ false
]
