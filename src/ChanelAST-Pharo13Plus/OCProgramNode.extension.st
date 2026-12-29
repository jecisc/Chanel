Extension { #name : 'OCProgramNode' }

{ #category : '*ChanelAST-Pharo13Plus' }
OCProgramNode >> allParents [
	^ parent
		ifNil: [ OrderedCollection new ]
		ifNotNil: [
			parent allParents
				addLast: parent;
				yourself ]
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCProgramNode >> canBeUselessNode [
	^ self isImmediateNode
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCProgramNode >> canHaveUselessChildren [
	"Return false if all the children of this node can be important and should not be remove by Chanel."

	^ true
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCProgramNode >> hasMessages [
	^ self sendNodes isNotEmpty
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCProgramNode >> isTempNamed: aSymbol [
	^ false
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCProgramNode >> nilAssignmentNodes [
	^ self assignmentNodes select: [ :assignment | assignment value value isNil ]
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCProgramNode >> removeFromTree [
	self parent removeNode: self
]
