"
Description
--------------------

I am a cleaner doing multiple cleanings in protocols. 

**I'll ensure that some methods are in the right protocol.**

For example #initialize should be in #initialization on the instance side, and in #'class initialization' on the class side.

Find more in `self methodsInSpecificProtocolMap`, `self classSideMethodsInSpecificProtocolMap` and `self testMethodsInSpecificProtocolMap`.

**I'll update some protocols to follow convensions.**

For example I'll update initialize-release to initialization. Find more in `self protocolsToCleanMap`.

**I'll ensure tests are in the protocol ""tests"", or in a longer one starting with ""test""**

**I'll ensure the other methods of test cases are not in a protocol of tests**

For example I'll move a method #assertPoint: from #tests to #helpers.
"
Class {
	#name : 'ChanelProtocolsCleaner',
	#superclass : 'ChanelAbstractCleaner',
	#classVars : [
		'ClassSideMethodsInSpecificProtocolMap',
		'MethodsInSpecificProtocolMaps',
		'ProtocolsToCleanMap',
		'TestMethodsInSpecificProtocolMaps'
	],
	#category : 'Chanel-Cleaners',
	#package : 'Chanel',
	#tag : 'Cleaners'
}

{ #category : 'accessing' }
ChanelProtocolsCleaner class >> classSideMethodsInSpecificProtocolMap [

	^ ClassSideMethodsInSpecificProtocolMap ifNil: [
			  ClassSideMethodsInSpecificProtocolMap := self methodsInSpecificProtocolMap copy
				                                           at: #initialize put: #'class initialization';
				                                           at: #reset put: #'class initialization';
				                                           yourself ]
]

{ #category : 'accessing' }
ChanelProtocolsCleaner class >> group [

	^ #protocols
]

{ #category : 'accessing' }
ChanelProtocolsCleaner class >> methodsInSpecificProtocolMap [
	^ MethodsInSpecificProtocolMaps
		ifNil: [ MethodsInSpecificProtocolMaps := Dictionary new
				at: #initialize put: #initialization;
				at: #clone put: #copying;
				at: #copy put: #copying;
				at: #deepCopy put: #copying;
				at: #postCopy put: #copying;
				at: #veryDeepCopy put: #copying;
				at: #shallowCopy put: #copying;
				at: #= put: #comparing;
				at: #hash put: #comparing;
				at: #finalize put: #finalization;
				at: #finalizeValues put: #finalization;
				at: #isAbstract put: #testing;
				yourself ]
]

{ #category : 'accessing' }
ChanelProtocolsCleaner class >> protocolsToCleanMap [
	^ ProtocolsToCleanMap
		ifNil: [ ProtocolsToCleanMap := Dictionary new
				at: #(#'instance-creation') put: #'instance creation';
				at: #(#remove #removal) put: #removing;
				at: #(#'initialize-release') put: #initialization;
				at: #(#utils #utility) put: #utilities;
				at: #(#'filein/out' #'fileIn/Out' #'fileIn/out' #'filein/Out') put: #'file in/out';
				yourself ]
]

{ #category : 'accessing' }
ChanelProtocolsCleaner class >> testMethodsInSpecificProtocolMap [
	^ TestMethodsInSpecificProtocolMaps
		ifNil: [ TestMethodsInSpecificProtocolMaps := Dictionary new
				at: #setUp put: #running;
				at: #tearDown put: #running;
				yourself ]
]

{ #category : 'accessing' }
ChanelProtocolsCleaner >> classSideMethodsInSpecificProtocolMap [

	^ self class classSideMethodsInSpecificProtocolMap
]

{ #category : 'cleaning' }
ChanelProtocolsCleaner >> clean [

	| methods |
	methods := self configuration localMethodsWithoutExtensions.

	self cleanCloseProtocolsOf: methods.

	self ensureTestMethodsAreInRightProtocol: methods.

	self moveHelpersOutOfTests: methods.

	methods do: [ :method | (self specificProtocolMapFor: method) at: method selector ifPresent: [ :protocol | method ensureProtocol: protocol ] ].

	methods
		select: [ :method | method methodClass isTestCase ]
		thenDo: [ :method | self testMethodsInSpecificProtocolMap at: method selector ifPresent: [ :protocol | method ensureProtocol: protocol ] ]
]

{ #category : 'cleaning' }
ChanelProtocolsCleaner >> cleanCloseProtocolsOf: methods [
	self protocolsToCleanMap
		keysAndValuesDo: [ :olds :new |
			methods
				select: [ :meth | olds includes: meth protocolName ]
				thenDo: [ :meth | meth ensureProtocol: new ] ]
]

{ #category : 'cleaning' }
ChanelProtocolsCleaner >> ensureTestMethodsAreInRightProtocol: methods [

	methods
		select: [ :method | method isTestMethod and: [ (method protocolName beginsWith: 'test') not or: [ method protocolName = 'test' ] ] ]
		thenDo: [ :method | method ensureProtocol: #tests ]
]

{ #category : 'testing' }
ChanelProtocolsCleaner >> isProtocolOfTests: aProtocolName [
	"Somebody can have chosen a protocol such as 'tests - fixture' for methods that are not tests."

	((#( 'test' 'tests' ) includes: aProtocolName asString) or: [ #( 'test -' 'tests -' 'test-' 'tests-' ) anySatisfy: [ :prefix | aProtocolName beginsWith: prefix ] ]) ifFalse: [ ^ false ].
	^ #( 'data' 'fixture' 'help' 'support' 'util' ) noneSatisfy: [ :name | aProtocolName includesSubstring: name ]
]

{ #category : 'testing' }
ChanelProtocolsCleaner >> isTestHelper: aMethod [
	"A method without argument that has test in its name can be a test disabled by a prefix, such as _testMethod."

	(aMethod isInstanceSide and: [ aMethod methodClass isTestCase ]) ifFalse: [ ^ false ].
	^ (aMethod isTestMethod or: [ aMethod numArgs = 0 and: [ aMethod selector includesSubstring: 'test' ] ]) not
]

{ #category : 'accessing' }
ChanelProtocolsCleaner >> methodsInSpecificProtocolMap [
	^ self class methodsInSpecificProtocolMap
]

{ #category : 'cleaning' }
ChanelProtocolsCleaner >> moveHelpersOutOfTests: methods [

	methods
		select: [ :method | (self isTestHelper: method) and: [ self isProtocolOfTests: method protocolName ] ]
		thenDo: [ :method | method ensureProtocol: #helpers ]
]

{ #category : 'accessing' }
ChanelProtocolsCleaner >> protocolsToCleanMap [
	^ self class protocolsToCleanMap
]

{ #category : 'accessing' }
ChanelProtocolsCleaner >> specificProtocolMapFor: aMethod [

	^ aMethod isInstanceSide
		  ifTrue: [ self methodsInSpecificProtocolMap ]
		  ifFalse: [ self classSideMethodsInSpecificProtocolMap ]
]

{ #category : 'accessing' }
ChanelProtocolsCleaner >> testMethodsInSpecificProtocolMap [
	^ self class testMethodsInSpecificProtocolMap
]
