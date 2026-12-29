Class {
	#name : 'ChanelBaselineTest',
	#superclass : 'ChanelAbstractTest',
	#category : 'Chanel-Tests',
	#package : 'Chanel-Tests'
}

{ #category : 'tests' }
ChanelBaselineTest >> testCheckChanelIsUpdated [

	| baseline node workingCopy wasModified |
	baseline := BaselineOfChanel new.
	node := ChanelAST programNodeClass.
	workingCopy := 'Chanel' asPackage mcWorkingCopy.
	wasModified := workingCopy modified.
	"Chanel does not extend the AST classes itself, so the load continues."
	baseline checkChanelIsUpdated.
	node compile: 'chanelTemporaryExtension' classified: '*Chanel'.
	[ self should: [ baseline checkChanelIsUpdated ] raise: Error whoseDescriptionIncludes: 'Chanel was not updated' description: 'The load must stop' ] ensure: [
		node removeSelector: #chanelTemporaryExtension.
		workingCopy modified: wasModified ]
]
