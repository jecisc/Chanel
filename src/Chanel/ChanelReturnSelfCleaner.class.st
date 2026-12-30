"
Description
--------------------

I am a cleaner removing the `^ self` that ends a method, because a method without a return already returns self.

I do not touch the returns in blocks: they stop the execution of the method.
"
Class {
	#name : 'ChanelReturnSelfCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelReturnSelfCleaner class >> group [

	^ #deadCode
]

{ #category : 'cleaning' }
ChanelReturnSelfCleaner >> clean [

	self configuration localMethods
		select: [ :method | self hasUnnecessaryReturnSelf: method ast ]
		thenDo: [ :method |
				method ast statements last removeFromTree.
				method installAST ]
]

{ #category : 'testing' }
ChanelReturnSelfCleaner >> hasUnnecessaryReturnSelf: aMethodNode [
	"Return self is kept when it is the only statement, because the method would look like a method to implement, and when it has a comment, because the comment would be lost.
	It is also kept when the method can return something else, because in that case self is one of its answers, such as in `isRoot ifFalse: [ ^ parent root ]. ^ self`."

	| lastStatement |
	aMethodNode statements size > 1 ifFalse: [ ^ false ].
	lastStatement := aMethodNode statements last.
	^ (self isReturnSelf: lastStatement) and: [ lastStatement allComments isEmpty and: [ (aMethodNode allChildren select: [ :node | node isReturn ]) allSatisfy: [ :node | self isReturnSelf: node ] ] ]
]

{ #category : 'testing' }
ChanelReturnSelfCleaner >> isReturnSelf: aNode [

	^ aNode isReturn and: [ aNode value isVariable and: [ aNode value name = 'self' ] ]
]
