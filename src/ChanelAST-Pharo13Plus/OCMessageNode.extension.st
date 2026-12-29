Extension { #name : 'OCMessageNode' }

{ #category : '*ChanelAST-Pharo13Plus' }
OCMessageNode >> canHaveUselessChildren [
	^ false
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCMessageNode >> inlineAssignationFromArguments [
	| variable |
	variable := self arguments anyOne lastAssignmentVariable.
	self arguments do: #inlineLastStatement.

	"If my parent is an assignment with the same name, then it's useless to wrap me in another assigment."
	(self parent isAssignment and: [ self parent variable = variable ]) ifTrue: [ ^ self ].
	self replaceWith: (OCAssignmentNode variable: variable value: self copy)
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCMessageNode >> isConditionNecessarilyExecutingABranch [
	"I contains a collection of conditionals that will always end up executing one of their branch. So we know that at least one of the argument will be executed."

	^ #(#ifTrue:ifFalse: #ifFalse:ifTrue: #ifNil:ifNotNil: #ifNotNil:ifNil: #ifEmpty:ifNotEmpty: #ifNotEmpty:ifEmpty: #ifExists:ifAbsent:) includes: self selector
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCMessageNode >> isSelfSendTo: aSelector [
	^ self isSelfSend and: [  self selector = aSelector ]
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCMessageNode >> isSuperSendTo: aSelector [
	^ self isSuperSend and: [  self selector = aSelector ]
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCMessageNode class >> superSendTo: aSelector [
	"Since Pharo 14 #receiver:selector: needs a selector node, which older versions do not have. Parsing the message works on all of them."

	^ OCParser parseExpression: 'super ' , aSelector
]

{ #category : '*ChanelAST-Pharo13Plus' }
OCMessageNode >> wrapsInReturn [
	self parent isReturn ifTrue: [ ^ self ].

	self replaceWith: (OCReturnNode value: self copy)
]
