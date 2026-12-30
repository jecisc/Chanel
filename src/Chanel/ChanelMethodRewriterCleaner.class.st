"
Description
--------------------

I am an abstract cleaner for cleanings using Pharo's parse tree rewriter to update the contents of some methods.
"
Class {
	#name : 'ChanelMethodRewriterCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'testing' }
ChanelMethodRewriterCleaner class >> isAbstract [
	^ self = ChanelMethodRewriterCleaner
]

{ #category : 'cleaning' }
ChanelMethodRewriterCleaner >> clean [

	| rewriter |
	rewriter := self rewriter.
	self scope do: [ :method | (rewriter executeTree: method ast) ifTrue: [ method installAST ] ]
]

{ #category : 'testing' }
ChanelMethodRewriterCleaner >> isValueUsed: aNode [
	"Return true if the value of the node can be used, for example as an argument or as the result of a block."

	self flag: #pharo11. "#isUsed was renamed #isUsedAsReturnValue in Pharo 12."
	^ SystemVersion current major < 12
		  ifTrue: [ aNode isUsed ]
		  ifFalse: [ aNode isUsedAsReturnValue ]
]

{ #category : 'cleaning' }
ChanelMethodRewriterCleaner >> rewriter [
	"Return the rewriter to use to clean the methods."

	^ self subclassResponsibility
]

{ #category : 'cleaning' }
ChanelMethodRewriterCleaner >> scope [
	"Return all the methods that need to be cleaned. By default, all the methods of the packages, including their extensions of the classes of other packages."

	^ self configuration localMethods
]
