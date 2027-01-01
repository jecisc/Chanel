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

{ #category : 'testing' }
ChanelNilAssignationInInitializeCleaner class >> canAssignBeforeNil: aMethodChange [
	"Return true if a variable can already have a value when #initialize assigns nil to it: the superclass defines the variable, or #initialize runs a method that assigns it. The superclass can call the overrides of its methods, and a subclass can assign the variable before its super call."

	| names class sentSelectors |
	names := aMethodChange namesOfVariablesLosingNil.
	class := aMethodChange oldState methodClass.
	(class isTrait or: [ (class instVarNames includesAll: names) not ]) ifTrue: [ ^ true ].
	sentSelectors := aMethodChange newState ast sendNodes collect: #selector.
	^ class withAllSubclasses anySatisfy: [ :subclass |
			  subclass methods anySatisfy: [ :method |
					  (method ast assignmentNodes anySatisfy: [ :assignment | names includes: assignment variable name ]) and: [
						  method selector = #initialize or: [ (sentSelectors includes: method selector) or: [ (class superclass lookupSelector: method selector) isNotNil ] ] ] ] ]
]

{ #category : 'testing' }
ChanelNilAssignationInInitializeCleaner class >> canInitializeAgain: aClass in: aReport [
	"Return true if a method can send #initialize to an instance that already has values: an instance of the hierarchy sends it to itself, or the cleaned code sends it to an object that it did not just create."

	^ (aClass withAllSuperclasses , aClass allSubclasses anySatisfy: [ :class |
		   class methods anySatisfy: [ :method | (self initializeMessagesIn: method) anySatisfy: [ :message | message receiver isSelfVariable ] ] ]) or: [
		  aReport methods anySatisfy: [ :method | (self initializeMessagesIn: method) anySatisfy: [ :message | self canInitializeExistingInstance: message ] ] ]
]

{ #category : 'testing' }
ChanelNilAssignationInInitializeCleaner class >> canInitializeExistingInstance: aMessage [
	"The first messages of a cascade can fill the instance before #initialize."

	| receiver |
	receiver := aMessage receiver.
	(receiver isSelfVariable or: [ receiver isSuperVariable or: [ receiver isGlobalVariable ] ]) ifTrue: [ ^ false ].
	(receiver isMessage and: [ #( new new: basicNew basicNew: ) includes: receiver selector ]) ifFalse: [ ^ true ].
	^ aMessage isCascaded and: [ aMessage parent messages first ~~ aMessage ]
]

{ #category : 'accessing' }
ChanelNilAssignationInInitializeCleaner class >> group [

	^ #initialization
]

{ #category : 'accessing' }
ChanelNilAssignationInInitializeCleaner class >> initializeMessagesIn: aMethod [

	(aMethod sendsSelector: #initialize) ifFalse: [ ^ #(  ) ].
	^ aMethod ast sendNodes select: [ :message | message selector = #initialize ]
]

{ #category : 'reporting' }
ChanelNilAssignationInInitializeCleaner class >> reasonToCheck: aMethodChange in: aReport [

	^ ((self canAssignBeforeNil: aMethodChange) or: [ self canInitializeAgain: aMethodChange oldState methodClass in: aReport ])
		  ifTrue: [ '#initialize can be a reset, or nil can replace a value of the superclass' ]
		  ifFalse: [ nil ]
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
