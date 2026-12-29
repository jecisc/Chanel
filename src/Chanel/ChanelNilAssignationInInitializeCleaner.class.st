"
Description
--------------------

I remove all nil assignations in instance side initialize methods because most of the time they are not needed.
Be careful, in some cases, they are. 
"
Class {
	#name : 'ChanelNilAssignationInInitializeCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel',
	#package : 'Chanel'
}

{ #category : 'cleaning' }
ChanelNilAssignationInInitializeCleaner >> clean [
	"On the class side, #initialize can be executed again to reset the class, so its nil assignations are useful."

	self configuration localMethods
		select: [ :method | method isInstanceSide and: [ method selector = #initialize and: [ method ast nilAssignmentNodes isNotEmpty ] ] ]
		thenDo: [ :method |
				method ast nilAssignmentNodes do: #removeAssignations.
				method installAST ]
]
