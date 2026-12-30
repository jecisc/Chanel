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
			self tinyLogger: spec.

			spec
				package: 'Chanel' with: [ spec requires: #( 'TinyLogger' ) ];
				package: 'Chanel-Tests' with: [ spec requires: #( 'Chanel' ) ];
				package: 'Chanel-Tooling' with: [ spec requires: #( 'Chanel' ) ];
				package: 'Chanel-Tooling-Tests' with: [ spec requires: #( 'Chanel-Tooling' 'Chanel-Tests' ) ].

			spec
				group: 'Core' with: #( 'Chanel' );
				group: 'Tooling' with: #( 'Core' 'Chanel-Tooling' );
				group: 'Tests' with: #( 'Chanel-Tests' 'Chanel-Tooling-Tests' ) ].

	spec for: (self pharoVersionsFrom: 11) do: [
			spec
				package: 'Chanel-Pharo11Plus' with: [ spec requires: #( 'Chanel' ) ];
				package: 'Chanel-Pharo11Plus-Tests' with: [ spec requires: #( 'Chanel-Tests' 'Chanel-Pharo11Plus' ) ].

			spec
				group: 'Core' with: #( 'Chanel-Pharo11Plus' );
				group: 'Tests' with: #( 'Chanel-Pharo11Plus-Tests' ) ].

	spec for: #( #'pharo9.x' ) do: [
			spec
				package: 'Chanel-Pharo9';
				package: 'Chanel' with: [ spec requires: #( 'Chanel-Pharo9' ) ] ].

	spec for: #( #'pharo9.x' #'pharo10.x' #'pharo11.x' ) do: [
			self pharoBackwardCompatibility: spec.
			spec package: 'Chanel' with: [ spec requires: #( 'PharoBackwardCompatibility' ) ] ].

	"The prefix of the AST classes is RB up to Pharo 12 and OC since Pharo 13, so a package for each prefix extends them.
	If the name of these packages began with `Chanel-`, Pharo 9 to 11 would mark Chanel as modified when they load them."
	spec for: #( #'pharo9.x' #'pharo10.x' #'pharo11.x' #'pharo12.x' ) do: [
			spec
				package: 'ChanelAST-Pharo9To12';
				package: 'Chanel' with: [ spec requires: #( 'ChanelAST-Pharo9To12' ) ] ].

	spec for: (self pharoVersionsFrom: 13) do: [
			spec
				package: 'ChanelAST-Pharo13Plus';
				package: 'Chanel' with: [ spec requires: #( 'ChanelAST-Pharo13Plus' ) ] ]
]

{ #category : 'dependencies' }
BaselineOfChanel >> pharoBackwardCompatibility: spec [
   spec
    	baseline: 'PharoBackwardCompatibility'
    	with: [ spec repository: 'github://jecisc/PharoBackwardCompatibility:v1.x.x/src' ]
]

{ #category : 'baselines' }
BaselineOfChanel >> pharoVersionsFrom: aVersion [

	self flag: #pharo10. "BaselineOf implements this method since Pharo 11. Remove it when Chanel does not support Pharo 10 anymore."
	^ (aVersion to: SystemVersion current major) collect: [ :version | ('pharo' , version asString , '.x') asSymbol ]
]

{ #category : 'accessing' }
BaselineOfChanel >> projectClass [
	^ MetacelloCypressBaselineProject
]

{ #category : 'dependencies' }
BaselineOfChanel >> tinyLogger: spec [
	spec
		baseline: 'TinyLogger'
		with: [ spec
				loads: 'Core';
				repository: 'github://jecisc/TinyLogger:v1.x.x/src' ]
]
