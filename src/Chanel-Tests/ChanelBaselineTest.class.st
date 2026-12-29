Class {
	#name : 'ChanelBaselineTest',
	#superclass : 'ChanelAbstractTest',
	#category : 'Chanel-Tests',
	#package : 'Chanel-Tests'
}

{ #category : 'tests' }
ChanelBaselineTest >> testCheckChanelIsUpdated [
	"Chanel does not extend the AST classes itself, so the load continues."

	BaselineOfChanel new checkChanelIsUpdated
]

{ #category : 'tests' }
ChanelBaselineTest >> testStopIfExtendsAST [
	"The package of ChanelAST extends the AST classes, as Chanel did up to v2.0.0."

	self
		should: [ BaselineOfChanel new stopIfExtendsAST: ChanelAST package ]
		raise: Error
		whoseDescriptionIncludes: 'Chanel was not updated'
		description: 'The load must stop'
]
