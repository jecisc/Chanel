"
I hold the cleaners of Chanel, and what runs them on the packages of a project and reports their changes.

## Entry points

- `Chanel class>>#perfume:forPharo:` runs all the default cleaners on packages.
- `Chanel class>>#perfume:group:forPharo:` runs one group of cleaners and returns a `ChanelReport`, which lists the changes that can alter the behavior of the cleaned code.

## Interactions with other packages

- *Depends on*: `ChanelAST-Pharo13Plus` or `ChanelAST-Pharo9To12`, according to the version of Pharo, for the classes of the AST, and the project TinyLogger to log the changes.
- *Used by*: `Chanel-Pharo11Plus`, which adds a cleaner, and `Chanel-Tooling`, which lists what the cleaners cannot decide.
- *Must not depend on*: `Chanel-Tooling`, because the group `Core` of the baseline does not load it.

## Extension points

A subclass of `ChanelAbstractCleaner` is a new cleaner, in any package. `ChanelAbstractCleaner class>>#cleaners` finds it, so there is no list to update.
"
Class {
	#name : 'ManifestChanel',
	#superclass : 'PackageManifest',
	#category : 'Chanel-Manifest',
	#package : 'Chanel',
	#tag : 'Manifest'
}
