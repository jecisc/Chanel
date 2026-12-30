"
I hold the cleaners that use an API of Pharo that does not exist before Pharo 11.

## Interactions with other packages

- *Depends on*: `Chanel`, whose `ChanelAbstractCleaner` my cleaners subclass. It finds them by itself, so nothing references me.
"
Class {
	#name : 'ManifestChanelPharo11Plus',
	#superclass : 'PackageManifest',
	#category : 'Chanel-Pharo11Plus-Manifest',
	#package : 'Chanel-Pharo11Plus',
	#tag : 'Manifest'
}
