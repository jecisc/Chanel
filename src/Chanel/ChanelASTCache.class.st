"
I am the AST cache of the system during a cleaning. `Chanel>>#cleanWithSelectedCleaners:` installs me with `ChanelASTCache class>>#during:`, so that a cleaner finds the ASTs that the cleaners before it already parsed.

## Design Rationale

The cache of the system can drop the ASTs between two cleaners because it holds them weakly. Since Pharo 12, it also goes through all its entries each time it adds one, which is slow with thousands of methods. I hold the ASTs strongly, but only until the end of the cleaning.

## Invariants and Assumptions

A cleaner that modifies an AST must install it with `CompiledMethod>>#installAST` or `#install`. Otherwise the next cleaners find an AST that does not match its method.

## Variables

### Instance variables

- **asts** (`IdentityDictionary of CompiledMethod to AST`): the ASTs asked for since the beginning of the cleaning.
- **systemCache** (`OCASTCache`): the cache that I replace. It is an `ASTCache` before Pharo 13.
"
Class {
	#name : 'ChanelASTCache',
	#superclass : 'Object',
	#instVars : [
		'asts',
		'systemCache'
	],
	#category : 'Chanel-Core',
	#package : 'Chanel',
	#tag : 'Core'
}

{ #category : 'instance creation' }
ChanelASTCache class >> during: aBlock [
	"Execute the block with a new instance of me in place of the AST cache of the system."

	| cacheClass systemCache |
	cacheClass := ChanelAST astCacheClass.
	systemCache := cacheClass default.
	cacheClass default: (self new
			 systemCache: systemCache;
			 yourself).
	^ aBlock ensure: [ cacheClass default: systemCache ]
]

{ #category : 'accessing' }
ChanelASTCache >> at: aCompiledMethod [
	"The system cache knows the ASTs that a method holds itself, such as the ones of the methods with a metalink."

	((aCompiledMethod hasProperty: #ast) or: [ aCompiledMethod hasProperty: #reflectiveMethod ]) ifTrue: [ ^ systemCache at: aCompiledMethod ].

	^ asts at: aCompiledMethod ifAbsentPut: [ ChanelAST astCacheClass cacheMissStrategy getASTFor: aCompiledMethod ]
]

{ #category : 'accessing' }
ChanelASTCache >> at: aCompiledMethod put: anAST [

	^ asts at: aCompiledMethod put: anAST
]

{ #category : 'initialization' }
ChanelASTCache >> initialize [

	super initialize.
	self reset
]

{ #category : 'removing' }
ChanelASTCache >> removeKey: aCompiledMethod ifAbsent: aBlock [

	^ asts removeKey: aCompiledMethod ifAbsent: aBlock
]

{ #category : 'initialization' }
ChanelASTCache >> reset [

	asts := IdentityDictionary new
]

{ #category : 'accessing' }
ChanelASTCache >> systemCache: aCache [

	systemCache := aCache
]
