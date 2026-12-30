"
Description
--------------------

I am a cleaner replacing equality to nil by calls to #isNil or #isNotNil.
"
Class {
	#name : 'ChanelNilEqualitySimplifierCleaner',
	#superclass : 'ChanelMethodRewriterCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelNilEqualitySimplifierCleaner class >> group [

	^ #expressions
]

{ #category : 'accessing' }
ChanelNilEqualitySimplifierCleaner class >> requirements [
	^ { ChanelMethodAliasesCleaner }
]

{ #category : 'cleaning' }
ChanelNilEqualitySimplifierCleaner >> rewriter [
	^ ChanelAST parseTreeRewriterClass new
		replace: '`@object = nil' with: '`@object isNil';
		replace: '`@object == nil' with: '`@object isNil';
		replace: '`@object ~= nil' with: '`@object isNotNil';
		replace: '`@object ~~ nil' with: '`@object isNotNil';
		yourself
]
