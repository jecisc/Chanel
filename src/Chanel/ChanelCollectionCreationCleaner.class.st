"
Description
--------------------

I simplify the creation of the most used collections:

- `Set new addAll: items; yourself` becomes `Set withAll: items`.
- `Set new add: item; yourself` becomes `Set with: item`.

I do not touch `Set new addAll: items` without `#yourself`, because it returns the items and not the set.
"
Class {
	#name : 'ChanelCollectionCreationCleaner',
	#superclass : 'ChanelMethodRewriterCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelCollectionCreationCleaner class >> group [

	^ #expressions
]

{ #category : 'cleaning' }
ChanelCollectionCreationCleaner >> rewriter [

	| rewriter |
	rewriter := ChanelAST parseTreeRewriterClass new.
	#( 'Set' 'IdentitySet' 'OrderedCollection' 'Bag' ) do: [ :className |
			rewriter
				replace: className , ' new addAll: ``@items; yourself' with: className , ' withAll: ``@items';
				replace: className , ' new add: ``@item; yourself' with: className , ' with: ``@item' ].
	^ rewriter
]
