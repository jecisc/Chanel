"
Description
--------------------

I am an abstract class to define the basice behavior of a cleaner. 

Each of my subclasses represents a kind of cleaning to apply on the project to clean.

I am configured with an instance of Chanel to get the elements to clean.

You can find the full list of cleaners running `ChanelAbstractCleaner cleaners`, and the ones running when the user does not select them with `ChanelAbstractCleaner defaultCleaners`. 
Override #isEnabledByDefault on the class side to exclude a cleaner from the default ones.

A default cleaner has to override #group on the class side, so that `Chanel class>>#perfume:group:forPharo:` runs it. 
If some of its changes can alter the behavior of the code, override #reasonToCheck:in: on the class side to list them in the `ChanelReport`.

Public API and Key Messages
--------------------

- #clean 		Method executed to launch the specific cleaning of a cleaner.
	 
Internal Representation and Key Implementation Points.
--------------------

    Instance Variables
	configuration:		<aChanel>		An instance of Chanel representing the configuration of the cleaning.

"
Class {
	#name : 'ChanelAbstractCleaner',
	#superclass : 'Object',
	#instVars : [
		'configuration'
	],
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelAbstractCleaner class >> cleaners [
	^ self allSubclasses reject: #isAbstract
]

{ #category : 'instance creation' }
ChanelAbstractCleaner class >> configuration: aChanel [
	^ self new
		configuration: aChanel;
		yourself
]

{ #category : 'accessing' }
ChanelAbstractCleaner class >> defaultCleaners [
	"Return the cleaners to run when the user does not select them."

	^ self cleaners select: #isEnabledByDefault
]

{ #category : 'accessing' }
ChanelAbstractCleaner class >> defaultCleanersOfGroup: aSymbol [

	^ self defaultCleaners select: [ :cleaner | cleaner group = aSymbol ]
]

{ #category : 'reporting' }
ChanelAbstractCleaner class >> describe: aCleanerReport on: aStream [
	"Override me to add details on the changes to the report. Write one line for each detail."

	
]

{ #category : 'reporting' }
ChanelAbstractCleaner class >> describeWorkLeftIn: aReport on: aStream [
	"Override me to list what the user has to decide even if the cleaner changed nothing. Write one line for each item."

	
]

{ #category : 'accessing' }
ChanelAbstractCleaner class >> group [
	"Return the group of `ChanelAbstractCleaner groups` in which the cleaner runs, or nil if it runs only when the user selects it."

	^ nil
]

{ #category : 'accessing' }
ChanelAbstractCleaner class >> groups [
	"Return the groups in the order to run them because some prepare the next ones."

	^ #( protocols expressions tests conditionals initialization deadCode )
]

{ #category : 'testing' }
ChanelAbstractCleaner class >> isAbstract [
	^ self = ChanelAbstractCleaner
]

{ #category : 'testing' }
ChanelAbstractCleaner class >> isAvailableForPharo: anInteger [
	^ true
]

{ #category : 'testing' }
ChanelAbstractCleaner class >> isEnabledByDefault [
	"Return false if the cleaner should run only when the user selects it."

	^ true
]

{ #category : 'accessing' }
ChanelAbstractCleaner class >> model [
  self flag: #pharo10.

  "This is because in P9 and before AITopologicalSorting class>>#sort:followingIncomingProperty: was returning nodes and now is returning the elements. Thus we keep that for compatibility until P10 is the latest version supported."^self
]

{ #category : 'reporting' }
ChanelAbstractCleaner class >> reasonToCheck: aMethodChange in: aReport [
	"Return why the change can alter the behavior of the code, or nil if the user does not need to check it."

	^ nil
]

{ #category : 'reporting' }
ChanelAbstractCleaner class >> reasonToCheckRemoval: aMethodChange [

	^ (aMethodChange isRemoval and: [ aMethodChange oldState hasComment ])
		  ifTrue: [ 'the removed method has a comment' ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
ChanelAbstractCleaner class >> requirements [
	"Returns the list of cleaners that should run before this cleaner"

	^ #()
]

{ #category : 'cleaning' }
ChanelAbstractCleaner >> clean [
	self subclassResponsibility
]

{ #category : 'accessing' }
ChanelAbstractCleaner >> configuration [
	^ configuration
]

{ #category : 'accessing' }
ChanelAbstractCleaner >> configuration: anObject [
	configuration := anObject
]

{ #category : 'accessing' }
ChanelAbstractCleaner >> minimalPharoVersion [
	^ self configuration minimalPharoVersion
]
