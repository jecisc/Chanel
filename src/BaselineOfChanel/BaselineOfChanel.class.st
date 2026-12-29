"
I am a baseline to define the structure and dependencies of the Chanel project.
"
Class {
	#name : 'BaselineOfChanel',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfChanel',
	#package : 'BaselineOfChanel'
}

{ #category : 'doits' }
BaselineOfChanel >> aliasASTClasses [
	"The prefix of the AST classes is RB up to Pharo 12 and OC since Pharo 13. Chanel extends them under their new names, so these names need to exist before it is loaded."

	self removeASTExtensions.
	#( #ProgramNode #ArrayNode #AssignmentNode #BlockNode #LiteralArrayNode #MessageNode #MethodNode #PragmaNode #ReturnNode #VariableNode
	   #ParseTreeRewriter #ParseTreeSearcher #SimpleFormatter ) do: [ :name |
		self class environment at: ('OC' , name) asSymbol put: (self class environment at: ('RB' , name) asSymbol) ]
]

{ #category : 'baselines' }
BaselineOfChanel >> baseline: spec [

	<baseline>
	spec for: #common do: [
		self
			iterators: spec;
			tinyLogger: spec.

		spec
			package: 'Chanel' with: [ spec requires: #( 'Iterators' 'TinyLogger' ) ];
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

	spec for: #( #'pharo9.x' #'pharo10.x' #'pharo11.x' #'pharo12.x' ) do: [
		spec package: 'Chanel' with: [ spec preLoadDoIt: #aliasASTClasses ] ]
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

{ #category : 'doits' }
BaselineOfChanel >> removeASTExtensions [
	"If Chanel is already in the image, the load would add its AST extensions under the new class names, then remove them under the old names, and lose them. I remove them before, without marking the package as modified, else Pharo would ask to merge."

	| package wasModified |
	package := 'Chanel' asPackageIfAbsent: [ ^ self ].
	wasModified := package mcWorkingCopy modified.
	package extensionMethods
		select: [ :method | method methodClass name beginsWith: 'RB' ]
		thenDo: [ :method | method removeFromSystem ].
	package mcWorkingCopy modified: wasModified
]

{ #category : 'dependencies' }
BaselineOfChanel >> tinyLogger: spec [
	spec
		baseline: 'TinyLogger'
		with: [ spec
				loads: 'Core';
				repository: 'github://jecisc/TinyLogger:v1.x.x/src' ]
]
