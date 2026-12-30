"
I hold what depends on the names of the classes of the AST, whose prefix is OC since Pharo 13: the class `ChanelAST`, which gives them, and the extensions that the cleaners need.

## Interactions with other packages

- *Used by*: `Chanel`, which never names a class of the AST itself.

## Platform and loading

The baseline loads me from Pharo 13. Before, it loads `ChanelAST-Pharo9To12`, which holds the same code for the prefix RB. Make each change in both packages, unless it is specific to some versions.

## Design Rationale

My name does not begin with `Chanel-`, because Pharo 9 to 11 would mark the package `Chanel` as modified when they load my extensions.
"
Class {
	#name : 'ManifestChanelASTPharo13Plus',
	#superclass : 'PackageManifest',
	#category : 'ChanelAST-Pharo13Plus-Manifest',
	#package : 'ChanelAST-Pharo13Plus',
	#tag : 'Manifest'
}
