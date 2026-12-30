"
I hold what helps tools to clean a project with Chanel, such as the skills of AI agents. The cleaners do not need me.

Start from `ChanelManualChecks class>>#on:`. It lists what the cleaners cannot decide, so that a tool does not have to search it itself.

## Interactions with other packages

- *Depends on*: `Chanel`, to know the variables that a cleaning can remove.

## Platform and loading

The group `Tooling` of the baseline loads the cleaners and me. The group `Core` does not load me.
"
Class {
	#name : 'ManifestChanelTooling',
	#superclass : 'PackageManifest',
	#category : 'Chanel-Tooling-Manifest',
	#package : 'Chanel-Tooling',
	#tag : 'Manifest'
}
