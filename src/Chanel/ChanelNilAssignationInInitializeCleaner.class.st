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

	self configuration localMethods iterator | #isInstanceSide selectIt | [ :method | method selector = #initialize ] selectIt | [ :method | method ast nilAssignmentNodes isNotEmpty ] selectIt
	| [ :method | method ast nilAssignmentNodes do: #removeAssignations ] doIt > #installAST doIt
]
