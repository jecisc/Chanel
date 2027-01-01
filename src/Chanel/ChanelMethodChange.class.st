"
I represent a method before and after a cleaning. `ChanelReport` creates me.

## Variables

### Instance variables

- **name** (`String`): the class and the selector of the method, such as `Chanel>>#packages`.
- **oldState** (`ChanelMethodState`): the method before the cleaning.
- **newState** (`ChanelMethodState`): the method after the cleaning. It is `nil` when the method was removed.
- **reasonToCheck** (`String`): why the change can alter the behavior of the code. It is `nil` when there is nothing to check.
"
Class {
	#name : 'ChanelMethodChange',
	#superclass : 'Object',
	#instVars : [
		'name',
		'oldState',
		'newState',
		'reasonToCheck'
	],
	#category : 'Chanel-Report',
	#package : 'Chanel',
	#tag : 'Report'
}

{ #category : 'testing' }
ChanelMethodChange >> hasEffect [

	^ self isRemoval or: [ (oldState hasSameCodeAs: newState) not ]
]

{ #category : 'testing' }
ChanelMethodChange >> isCodeChange [

	^ self isRemoval or: [ oldState sourceCode ~= newState sourceCode ]
]

{ #category : 'testing' }
ChanelMethodChange >> isProtocolChange [

	^ self isRemoval not and: [ oldState protocolName ~= newState protocolName ]
]

{ #category : 'testing' }
ChanelMethodChange >> isRemoval [

	^ newState isNil
]

{ #category : 'accessing' }
ChanelMethodChange >> name [

	^ name
]

{ #category : 'accessing' }
ChanelMethodChange >> name: aString [

	name := aString
]

{ #category : 'accessing' }
ChanelMethodChange >> namesOfVariablesLosingNil [
	"Return the names of the variables to which the old code assigned nil. In `first := second := nil`, there are two of them."

	^ (oldState ast nilAssignmentNodes flatCollect: [ :assignment |
			   (assignment allParents select: #isAssignment)
				   add: assignment;
				   yourself ]) collect: [ :assignment | assignment variable name ]
]

{ #category : 'testing' }
ChanelMethodChange >> needsCheck [

	^ reasonToCheck isNotNil
]

{ #category : 'accessing' }
ChanelMethodChange >> newState [

	^ newState
]

{ #category : 'accessing' }
ChanelMethodChange >> newState: aMethodState [

	newState := aMethodState
]

{ #category : 'accessing' }
ChanelMethodChange >> oldState [

	^ oldState
]

{ #category : 'accessing' }
ChanelMethodChange >> oldState: aMethodState [

	oldState := aMethodState
]

{ #category : 'accessing' }
ChanelMethodChange >> reasonToCheck [

	^ reasonToCheck
]

{ #category : 'accessing' }
ChanelMethodChange >> reasonToCheck: aString [

	reasonToCheck := aString
]
