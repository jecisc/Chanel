"
I am a baseline to define the structure and dependencies of the Chanel project.
"
Class {
	#name : 'BaselineOfChanel',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfChanel',
	#package : 'BaselineOfChanel'
}

{ #category : 'baselines' }
BaselineOfChanel >> baseline: spec [

	<baseline>
	spec for: #common do: [
		self
			iterators: spec;
			tinyLogger: spec.

		spec
			package: 'Chanel' with: [
				spec
					requires: #( 'Iterators' 'TinyLogger' );
					postLoadDoIt: #checkChanelIsUpdated ];
			package: 'Chanel-Tests' with: [ spec requires: #( 'Chanel' ) ].

		spec
			group: 'Core' with: #( 'Chanel' );
			group: 'Tests' with: #( 'Chanel-Tests' ) ].

	spec for: (self pharoVersionsFrom: 11) do: [
		spec
			package: 'Chanel-Pharo11Plus' with: [ spec requires: #( 'Chanel' ) ];
			package: 'Chanel-Pharo11Plus-Tests' with: [ spec requires: #( 'Chanel-Tests' 'Chanel-Pharo11Plus' ) ].

		spec
			group: 'Core' with: #( 'Chanel-Pharo11Plus' );
			group: 'Tests' with: #( 'Chanel-Pharo11Plus-Tests' ) ].

	spec for: #(#'pharo9.x' ) do: [
		spec
			package: 'Chanel-Pharo9';
			package: 'Chanel' with: [ spec requires: #( 'Chanel-Pharo9' ) ] ].

	spec for: #( #'pharo9.x' #'pharo10.x' #'pharo11.x' ) do: [
		self pharoBackwardCompatibility: spec.
		spec package: 'Chanel' with: [ spec requires: #( 'PharoBackwardCompatibility')] ].

	"The prefix of the AST classes is RB up to Pharo 12 and OC since Pharo 13, so a package for each prefix extends them.
	If the name of these packages began with `Chanel-`, Pharo 9 to 11 would mark Chanel as modified when they load them."
	spec for: #( #'pharo9.x' #'pharo10.x' #'pharo11.x' #'pharo12.x' ) do: [
		spec
			package: 'Chanel' with: [ spec includes: #( 'ChanelAST-Pharo9To12' ) ];
			package: 'ChanelAST-Pharo9To12' with: [ spec requires: #( 'Chanel' ) ] ].

	spec for: (self pharoVersionsFrom: 13) do: [
		spec
			package: 'Chanel' with: [ spec includes: #( 'ChanelAST-Pharo13Plus' ) ];
			package: 'ChanelAST-Pharo13Plus' with: [ spec requires: #( 'Chanel' ) ] ]
]

{ #category : 'actions' }
BaselineOfChanel >> checkChanelIsUpdated [
	"Up to v2.0.0, the package Chanel extended the AST classes itself. If it still does, the user has cancelled its update.
	The packages loaded next would then replace these methods and the changes made to them, so stop here."

	self stopIfExtendsAST: 'Chanel' asPackage
]

{ #category : 'dependencies' }
BaselineOfChanel >> iterators: spec [
	spec
		baseline: 'Iterators'
		with: [ spec
				loads: #('core' 'collections' 'shell-dsl' 'inspector-extensions');
				repository: 'github://juliendelplanque/Iterators:v1.x.x/src' ]
]

{ #category : 'dependencies' }
BaselineOfChanel >> pharoBackwardCompatibility: spec [
   spec
    	baseline: 'PharoBackwardCompatibility'
    	with: [ spec repository: 'github://jecisc/PharoBackwardCompatibility:v1.x.x/src' ]
]

{ #category : 'baselines' }
BaselineOfChanel >> pharoVersionsFrom: aVersion [
	^ (aVersion to: SystemVersion current major) collect: [ :v | ('pharo' , v asString , '.x') asSymbol ]
]

{ #category : 'accessing' }
BaselineOfChanel >> projectClass [
	^ MetacelloCypressBaselineProject
]

{ #category : 'actions' }
BaselineOfChanel >> stopIfExtendsAST: aPackage [

	(aPackage extensionMethods anySatisfy: [ :method |
		 #( 'RB' 'OC' ) anySatisfy: [ :prefix | method methodClass name beginsWith: prefix ] ]) ifFalse: [ ^ self ].

	self error: 'Chanel was not updated, so the load stops to keep your changes. Save them, then load Chanel again and choose Load.'
]

{ #category : 'dependencies' }
BaselineOfChanel >> tinyLogger: spec [
	spec
		baseline: 'TinyLogger'
		with: [ spec
				loads: 'Core';
				repository: 'github://jecisc/TinyLogger:v1.x.x/src' ]
]
