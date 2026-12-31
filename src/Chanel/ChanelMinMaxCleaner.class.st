"
Description
--------------------

I am a cleaner replacing the comparisons that compute a minimum or a maximum by #min: or #max:. For example, `size > 10 ifTrue: [ 10 ] ifFalse: [ size ]` becomes `size min: 10`, and `size > 10 ifTrue: [ size := 10 ]` becomes `size := size min: 10`.

I do not change the methods named #min: and #max:, because they could call each other without end.

I cannot know if the values are numbers. #min: and #max: expect a block on a string, and compare each coordinate of a point. Thus, the report marks my changes when none of the values is a number of the code.
"
Class {
	#name : 'ChanelMinMaxCleaner',
	#superclass : 'ChanelMethodRewriterCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelMinMaxCleaner class >> group [

	^ #conditionals
]

{ #category : 'reporting' }
ChanelMinMaxCleaner class >> messagesIntroducedBy: aMethodChange [

	| oldMessages |
	oldMessages := aMethodChange oldState messages.
	^ aMethodChange newState messages select: [ :message | (#( min: max: ) includes: message selector) and: [ (oldMessages includes: message) not ] ]
]

{ #category : 'reporting' }
ChanelMinMaxCleaner class >> reasonToCheck: aMethodChange in: aReport [
	"If one of the values is a number of the code, the other one is a number too."

	| messages |
	messages := self messagesIntroducedBy: aMethodChange.
	(messages allSatisfy: [ :message | (self valuesOf: message) anySatisfy: [ :node | node isLiteralNode and: [ node value isNumber ] ] ]) ifFalse: [
		^ 'the values can be something else than numbers, such as strings or points' ].
	^ (messages anySatisfy: [ :message | (self valuesOf: message) anySatisfy: #isMessage ])
		  ifTrue: [ 'a value was evaluated twice, it can have side effects' ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
ChanelMinMaxCleaner class >> requirements [
	"These cleaners move the returns and the assignments out of the branches, so I can replace what remains."

	^ {
		  ChanelExtractReturnFromAllBranchesCleaner.
		  ChanelExtractAssignationsFromConditionals.
		  ChanelRemoveUnecesaryNotCleaner }
]

{ #category : 'reporting' }
ChanelMinMaxCleaner class >> valuesOf: aMessageNode [

	^ {
		  aMessageNode receiver.
		  aMessageNode arguments first }
]

{ #category : 'cleaning' }
ChanelMinMaxCleaner >> addReplacementsOf: comparison withReceiverIfTrue: receiverSelector withArgumentIfTrue: argumentSelector to: rewriter [
	"The first selector returns the receiver of the comparison if this comparison is true, and the second selector returns its argument."

	{
		('``@first <comparison> ``@second ifTrue: [ ``@first ] ifFalse: [ ``@second ]' -> receiverSelector).
		('``@first <comparison> ``@second ifFalse: [ ``@second ] ifTrue: [ ``@first ]' -> receiverSelector).
		('``@first <comparison> ``@second ifTrue: [ ``@second ] ifFalse: [ ``@first ]' -> argumentSelector).
		('``@first <comparison> ``@second ifFalse: [ ``@first ] ifTrue: [ ``@second ]' -> argumentSelector) } do: [ :replacement |
		rewriter replace: (replacement key copyReplaceAll: '<comparison>' with: comparison) with: '``@first ' , replacement value , ' ``@second' when: [ :node | self canReplace: node ] ].
	{
		('`variable <comparison> ``@second ifTrue: [ `variable := ``@second ]' -> argumentSelector).
		('`variable <comparison> ``@second ifFalse: [ `variable := ``@second ]' -> receiverSelector).
		('``@second <comparison> `variable ifTrue: [ `variable := ``@second ]' -> receiverSelector).
		('``@second <comparison> `variable ifFalse: [ `variable := ``@second ]' -> argumentSelector) } do: [ :replacement |
			rewriter
				replace: (replacement key copyReplaceAll: '<comparison>' with: comparison)
				with: '`variable := `variable ' , replacement value , ' ``@second'
				when: [ :node | (self canReplace: node) and: [ (self isValueUsed: node) not ] ] ]
]

{ #category : 'testing' }
ChanelMinMaxCleaner >> canReplace: aMessageNode [
	"The methods #min: and #max: use a comparison. With a replacement, they could call each other without end."

	^ (#( min: max: ) includes: aMessageNode methodNode selector) not
]

{ #category : 'cleaning' }
ChanelMinMaxCleaner >> rewriter [

	| rewriter |
	rewriter := ChanelAST parseTreeRewriterClass new.
	{
		(#( '<' '<=' ) -> #( 'min:' 'max:' )).
		(#( '>' '>=' ) -> #( 'max:' 'min:' )) } do: [ :rule |
			rule key do: [ :comparison |
					self
						addReplacementsOf: comparison
						withReceiverIfTrue: rule value first
						withArgumentIfTrue: rule value second
						to: rewriter ] ].
	^ rewriter
]
