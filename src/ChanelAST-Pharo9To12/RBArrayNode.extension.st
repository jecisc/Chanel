Extension { #name : 'RBArrayNode' }

{ #category : '*ChanelAST-Pharo9To12' }
RBArrayNode >> canBeUselessNode [
	^ true
]

{ #category : '*ChanelAST-Pharo9To12' }
RBArrayNode >> canHaveUselessChildren [
	^ false
]
