"
I hold the tests of `Chanel`.

- `ChanelTest>>#testSmokeTest` runs Chanel on its own packages, so it changes their code in the image. Commit your changes before you run it, and reload the packages after it.
- `ChanelAbstractCleanerTest` and `ChanelMethodRewriterCleanerTest` are the superclasses of the tests of a cleaner, for the other test packages too. They compile the methods to clean in a temporary class.
"
Class {
	#name : 'ManifestChanelTests',
	#superclass : 'PackageManifest',
	#category : 'Chanel-Tests-Manifest',
	#package : 'Chanel-Tests',
	#tag : 'Manifest'
}
