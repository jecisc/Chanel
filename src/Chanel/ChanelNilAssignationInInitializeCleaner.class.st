"
Description
--------------------

I remove all nil assignations in instance side initialize methods because most of the time they are not needed.
Be careful, in some cases, they are. 
"
Class {
	#name : 'ChanelNilAssignationInInitializeCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelNilAssignationInInitializeCleaner class >> group [

	^ #initialization
]

{ #category : 'reporting' }
ChanelNilAssignationInInitializeCleaner class >> reasonToCheck: aMethodChange in: aReport [

	^ '#initialize can be a reset, or nil can replace a value of the superclass'
]

{ #category : 'cleaning' }
ChanelNilAssignationInInitializeCleaner >> clean [
	"On the class side, #initialize can be executed again to reset the class, so its nil assignations are useful."

	self configuration localMethods
		select: [ :method | method isInstanceSide and: [ method selector = #initialize and: [ method ast nilAssignmentNodes isNotEmpty ] ] ]
		thenDo: [ :method |
				method ast nilAssignmentNodes do: #removeAssignations.
				method installAST ]
]
