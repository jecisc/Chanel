Extension { #name : 'CompiledMethod' }

{ #category : '*Chanel' }
CompiledMethod >> ensureProtocol: aSymbol [
	self protocolName = aSymbol ifTrue: [ ^ self ].

	('Updating protocol of: ' , self printString , ' from ' , self protocolName , ' to ' , aSymbol) record.
	self protocol: aSymbol
]

{ #category : '*Chanel' }
CompiledMethod >> hasMessages [
	^ self ast hasMessages
]

{ #category : '*Chanel' }
CompiledMethod >> hasPragma [
	^ self pragmas isNotEmpty
]

{ #category : '*Chanel' }
CompiledMethod >> installAST [
	"In Chanel we update some ASTs. This method install the updated AST."

	"In case the update of ast introduce a direct call to self, we do not take the risk to update the AST to not introduce an infinite loop.
	Instead we forget the updated AST."

	(self ast sendNodes anySatisfy: [ :message | message isSelfSendTo: self selector ]) ifTrue: [ ^ ChanelAST astCacheClass default removeKey: self ifAbsent: [ ] ].

	self ast install
]

{ #category : '*Chanel' }
CompiledMethod >> isClassInitializer [
	"When Pharo loads a package, it sends `initialize` only to the classes that define this method themselves. Without it, the class would not be initialized anymore, even if it inherits the same method."

	^ self selector = #initialize and: [ self isInstanceSide not ]
]

{ #category : '*Chanel' }
CompiledMethod >> isIgnoredByCleaner: aCleaner [
	"Return true if a pragma of the method asks to ignore all the cleaners or this one."

	^ self pragmas anySatisfy: [ :pragma | pragma selector = #ignoreChanel or: [ pragma selector = #ignoreChanelCleaners: and: [ (pragma argumentAt: 1) includes: aCleaner name ] ] ]
]

{ #category : '*Chanel' }
CompiledMethod >> isInstanceSide [
	^ self methodClass isInstanceSide
]

{ #category : '*Chanel' }
CompiledMethod >> removeMethod [
	('Removing: ' , self printString) record.
	self removeFromSystem
]
