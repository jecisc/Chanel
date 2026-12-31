"
A ChanelMinMaxCleanerTest is a test class for testing the behavior of ChanelMinMaxCleaner
"
Class {
	#name : 'ChanelMinMaxCleanerTest',
	#superclass : 'ChanelMethodRewriterCleanerTest',
	#category : 'Chanel-Tests-Cleaners',
	#package : 'Chanel-Tests',
	#tag : 'Cleaners'
}

{ #category : 'helpers' }
ChanelMinMaxCleanerTest >> expressionWithNoReplacement [

	^ 'test := test min: 10'
]

{ #category : 'accessing' }
ChanelMinMaxCleanerTest >> fakeVariableNames [

	^ #( #test )
]

{ #category : 'helpers' }
ChanelMinMaxCleanerTest >> replacementPair [

	^ 'test > 10 ifTrue: [ test := 10 ]' -> 'test := test min: 10'
]

{ #category : 'running' }
ChanelMinMaxCleanerTest >> setUp [

	super setUp.
	class := self createDefaultClass
]

{ #category : 'tests' }
ChanelMinMaxCleanerTest >> testAssignmentWithVariableAsArgument [

	#( '<' '<=' ) do: [ :selector |
			self assert: '10 ' , selector , ' test ifTrue: [ test := 10 ]' isRewrittenAs: 'test := test min: 10'.
			self assert: '10 ' , selector , ' test ifFalse: [ test := 10 ]' isRewrittenAs: 'test := test max: 10' ].
	#( '>' '>=' ) do: [ :selector |
			self assert: '10 ' , selector , ' test ifTrue: [ test := 10 ]' isRewrittenAs: 'test := test max: 10'.
			self assert: '10 ' , selector , ' test ifFalse: [ test := 10 ]' isRewrittenAs: 'test := test min: 10' ]
]

{ #category : 'tests' }
ChanelMinMaxCleanerTest >> testAssignmentWithVariableAsReceiver [

	#( '<' '<=' ) do: [ :selector |
			self assert: 'test ' , selector , ' 10 ifTrue: [ test := 10 ]' isRewrittenAs: 'test := test max: 10'.
			self assert: 'test ' , selector , ' 10 ifFalse: [ test := 10 ]' isRewrittenAs: 'test := test min: 10' ].
	#( '>' '>=' ) do: [ :selector |
			self assert: 'test ' , selector , ' 10 ifTrue: [ test := 10 ]' isRewrittenAs: 'test := test min: 10'.
			self assert: 'test ' , selector , ' 10 ifFalse: [ test := 10 ]' isRewrittenAs: 'test := test max: 10' ]
]

{ #category : 'tests' }
ChanelMinMaxCleanerTest >> testDoesNotReplaceAssignmentWhenItsValueIsUsed [
	"The conditional returns nil when the branch is not executed."

	self denyIsRewritten: '^ test > 10 ifTrue: [ test := 10 ]'
]

{ #category : 'tests' }
ChanelMinMaxCleanerTest >> testDoesNotReplaceInMinAndMax [
	"The replacement could send the message again to the other object, without end."

	#( min: max: ) do: [ :selector |
			| method |
			class compile: selector , ' aNumber ^ aNumber < self ifTrue: [ aNumber ] ifFalse: [ self ]'.
			method := class >> selector.
			self runCleaner.
			self assert: class >> selector identicalTo: method ]
]

{ #category : 'tests' }
ChanelMinMaxCleanerTest >> testDoesNotReplaceOtherBranches [

	self
		denyIsRewritten: '^ test > 10 ifTrue: [ 10 ] ifFalse: [ self bar ]';
		denyIsRewritten: 'test > 10 ifTrue: [ self bar. test := 10 ]'
]

{ #category : 'tests' }
ChanelMinMaxCleanerTest >> testReplacementsAreEquivalent [

	<ignoreChanelCleaners: #( ChanelMinMaxCleaner )>
	{
		(1 -> 2).
		(2 -> 1).
		(3 -> 3).
		(1 / 2 -> 0.25) } do: [ :pair |
			| first second |
			first := pair key.
			second := pair value.
			self assert: (first min: second) equals: (first <= second
					 ifTrue: [ first ]
					 ifFalse: [ second ]).
			self assert: (first max: second) equals: (first >= second
					 ifTrue: [ first ]
					 ifFalse: [ second ]) ]
]

{ #category : 'tests' }
ChanelMinMaxCleanerTest >> testValue [

	#( '<' '<=' ) do: [ :selector |
			self assert: '^ self size ' , selector , ' 10 ifTrue: [ self size ] ifFalse: [ 10 ]' isRewrittenAs: '^self size min: 10'.
			self assert: '^ self size ' , selector , ' 10 ifTrue: [ 10 ] ifFalse: [ self size ]' isRewrittenAs: '^self size max: 10'.
			self assert: '^ self size ' , selector , ' 10 ifFalse: [ 10 ] ifTrue: [ self size ]' isRewrittenAs: '^self size min: 10'.
			self assert: '^ self size ' , selector , ' 10 ifFalse: [ self size ] ifTrue: [ 10 ]' isRewrittenAs: '^self size max: 10' ].
	#( '>' '>=' ) do: [ :selector |
			self assert: '^ self size ' , selector , ' 10 ifTrue: [ self size ] ifFalse: [ 10 ]' isRewrittenAs: '^self size max: 10'.
			self assert: '^ self size ' , selector , ' 10 ifTrue: [ 10 ] ifFalse: [ self size ]' isRewrittenAs: '^self size min: 10'.
			self assert: '^ self size ' , selector , ' 10 ifFalse: [ 10 ] ifTrue: [ self size ]' isRewrittenAs: '^self size max: 10'.
			self assert: '^ self size ' , selector , ' 10 ifFalse: [ self size ] ifTrue: [ 10 ]' isRewrittenAs: '^self size min: 10' ]
]
