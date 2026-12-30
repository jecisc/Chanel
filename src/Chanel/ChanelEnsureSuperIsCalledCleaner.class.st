"
Description
--------------------

I am a cleaner checking that we do not miss some super calls:
- Ensure #setUp in TestCases always begins by `super setUp` (move it if not the first messand sent)
- Ensure #tearDown in TestCases always ends by `super tearDown` (move it if not the last messand sent)
- Ensure #initialize on instance side always has `super initialize`

"
Class {
	#name : 'ChanelEnsureSuperIsCalledCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelEnsureSuperIsCalledCleaner class >> group [

	^ #initialization
]

{ #category : 'reporting' }
ChanelEnsureSuperIsCalledCleaner class >> reasonToCheck: aMethodChange in: aReport [

	^ 'the super call can be missing on purpose'
]

{ #category : 'cleaning' }
ChanelEnsureSuperIsCalledCleaner >> clean [
	self configuration localMethods
		in: [ :methods |
			self
				ensureSuperSetUpForMethods: methods;
				ensureSuperTearDownForMethods: methods;
				ensureSuperInitializeForMethods: methods ]
]

{ #category : 'cleaning' }
ChanelEnsureSuperIsCalledCleaner >> ensureSuperInitializeForMethods: methods [

	methods
		select: [ :method | method isInstanceSide and: [ method selector = #initialize and: [ method hasMessages and: [ method sendNodes noneSatisfy: [ :node | node isSuperSendTo: #initialize ] ] ] ] ]
		thenDo: [ :method |
				method ast body addNodeFirst: (ChanelAST messageNodeClass superSendTo: #initialize).
				method installAST ]
]

{ #category : 'cleaning' }
ChanelEnsureSuperIsCalledCleaner >> ensureSuperSetUpForMethods: methods [

	methods
		select: [ :method | method methodClass isTestCase and: [ method selector = #setUp and: [ method hasMessages and: [ (method sendNodes first isSuperSendTo: #setUp) not ] ] ] ]
		thenDo: [ :method |
				method ast sendNodes
					select: [ :node | node isSuperSendTo: #setUp ]
					thenDo: #removeFromTree.
				method ast body addNodeFirst: (ChanelAST messageNodeClass superSendTo: #setUp).
				method installAST ]
]

{ #category : 'cleaning' }
ChanelEnsureSuperIsCalledCleaner >> ensureSuperTearDownForMethods: methods [

	methods
		select: [ :method | method methodClass isTestCase and: [ method selector = #tearDown and: [ method hasMessages and: [ (method sendNodes last isSuperSendTo: #tearDown) not ] ] ] ]
		thenDo: [ :method |
				method ast sendNodes
					select: [ :node | node isSuperSendTo: #tearDown ]
					thenDo: #removeFromTree.
				method ast body addNodeLast: (ChanelAST messageNodeClass superSendTo: #tearDown).
				method installAST ]
]
