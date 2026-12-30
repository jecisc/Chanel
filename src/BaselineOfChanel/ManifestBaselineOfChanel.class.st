"
I hold the baseline that loads Chanel with Metacello.

- The group `Core` loads the cleaners only. `Tooling` adds `Chanel-Tooling`, and `Tests` adds the tests.
- The packages that depend on the version of Pharo, such as `Chanel-Pharo11Plus` or `ChanelAST-Pharo13Plus`, are loaded only where they apply.
"
Class {
	#name : 'ManifestBaselineOfChanel',
	#superclass : 'PackageManifest',
	#category : 'BaselineOfChanel-Manifest',
	#package : 'BaselineOfChanel',
	#tag : 'Manifest'
}
