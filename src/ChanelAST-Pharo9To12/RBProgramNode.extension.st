Extension { #name : 'RBProgramNode' }

{ #category : '*ChanelAST-Pharo9To12' }
RBProgramNode >> allParents [
	^ parent
		ifNil: [ OrderedCollection new ]
		ifNotNil: [
			parent allParents
				addLast: parent;
				yourself ]
]

{ #category : '*ChanelAST-Pharo9To12' }
RBProgramNode >> canBeUselessNode [
	^ self isImmediateNode
]

{ #category : '*ChanelAST-Pharo9To12' }
RBProgramNode >> canHaveUselessChildren [
	"Return false if all the children of this node can be important and should not be remove by Chanel."

	^ true
]

{ #category : '*ChanelAST-Pharo9To12' }
RBProgramNode >> hasMessages [
	^ self sendNodes isNotEmpty
]

{ #category : '*ChanelAST-Pharo9To12' }
RBProgramNode >> isTempNamed: aSymbol [
	^ false
]

{ #category : '*ChanelAST-Pharo9To12' }
RBProgramNode >> nilAssignmentNodes [
	^ self assignmentNodes select: [ :assignment | assignment value value isNil ]
]

{ #category : '*ChanelAST-Pharo9To12' }
RBProgramNode >> removeFromTree [
	self parent removeNode: self
]
