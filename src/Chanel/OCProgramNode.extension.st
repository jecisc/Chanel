Extension { #name : 'OCProgramNode' }

{ #category : '*Chanel' }
OCProgramNode >> allParents [
	^ parent
		ifNil: [ OrderedCollection new ]
		ifNotNil: [
			parent allParents
				addLast: parent;
				yourself ]
]

{ #category : '*Chanel' }
OCProgramNode >> canBeUselessNode [
	^ self isImmediateNode
]

{ #category : '*Chanel' }
OCProgramNode >> canHaveUselessChildren [
	"Return false if all the children of this node can be important and should not be remove by Chanel."

	^ true
]

{ #category : '*Chanel' }
OCProgramNode >> hasMessages [
	^ self sendNodes isNotEmpty
]

{ #category : '*Chanel' }
OCProgramNode >> isTempNamed: aSymbol [
	^ false
]

{ #category : '*Chanel' }
OCProgramNode >> nilAssignmentNodes [
	^ self assignmentNodes select: [ :assignment | assignment value value isNil ]
]

{ #category : '*Chanel' }
OCProgramNode >> removeFromTree [
	self parent removeNode: self
]
