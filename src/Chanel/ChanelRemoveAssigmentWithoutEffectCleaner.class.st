"
Description
--------------------

I am a cleaner removing unecessary assigments.
"
Class {
	#name : 'ChanelRemoveAssigmentWithoutEffectCleaner',
	#superclass : 'ChanelMethodRewriterCleaner',
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelRemoveAssigmentWithoutEffectCleaner class >> group [

	^ #conditionals
]

{ #category : 'accessing' }
ChanelRemoveAssigmentWithoutEffectCleaner class >> requirements [
	^ { ChanelCutConditionalBranchesCleaner }
]

{ #category : 'cleaning' }
ChanelRemoveAssigmentWithoutEffectCleaner >> rewriter [
	^ ChanelAST parseTreeRewriterClass new
		replace: '`var := `var' with: '';
		yourself
]
