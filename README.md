# Chanel <img src="https://raw.githubusercontent.com/jecisc/Chanel/master/resources/perfume.png" width="35">

[![CI](https://github.com/jecisc/Chanel/actions/workflows/continuous.yml/badge.svg)](https://github.com/jecisc/Chanel/actions/workflows/continuous.yml)
[![Coverage Status](https://coveralls.io/repos/github/jecisc/Chanel/badge.svg?branch=master)](https://coveralls.io/github/jecisc/Chanel?branch=master)
[![Pharo version](https://img.shields.io/badge/Pharo-9.0-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-10-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-11-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-12-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-13-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-14-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-15-%23aac9ff.svg)](https://pharo.org/download)

Chanel is a code cleaner for Pharo. 

- [Chanel ](#chanel-)
	- [Installation](#installation)
	- [Quick start](#quick-start)
	- [Clean a project with an AI agent](#clean-a-project-with-an-ai-agent)
	- [Documentation](#documentation)
	- [Version management](#version-management)
	- [Smalltalk versions compatibility](#smalltalk-versions-compatibility)
	- [Contact](#contact)

## Installation

To install the project in your Pharo image execute:

```Smalltalk
    Metacello new
    	githubUser: 'jecisc' project: 'Chanel' commitish: 'v3.x.x' path: 'src';
    	baseline: 'Chanel';
    	load
```

To add it to your baseline:

```Smalltalk
    spec
    	baseline: 'Chanel'
    	with: [ spec repository: 'github://jecisc/Chanel:v3.x.x/src' ]
```

Note that you can replace the #v3.x.x by another branch such as #master or a tag such as #v3.0.0, #v3.? or #v3.0.?.

### Update

To update a version that is already in your image:

1. Save your own changes to Chanel.
2. Select the repository of Chanel in Iceberg. If it is on a branch, pull. If it is on a tag, fetch.
3. Execute this script:

```Smalltalk
    2 timesRepeat: [
    	Metacello new
    		githubUser: 'jecisc' project: 'Chanel' commitish: 'master' path: 'src';
    		baseline: 'Chanel';
    		get;
    		load ]
```

The first load brings the new code, and the second one the packages that were added to Chanel. If Pharo asks what to do with unsaved changes, choose `Load`.

You can replace `master` by the tag of a release, but not by `v3.x.x`: Iceberg does not move a tag that it already has.

If the cleaners fail after another way to update, such as a pull alone, the same steps repair them.

## Quick start

It is possible to clean a collection of packages using the #perfume: method.

```Smalltalk
packages := ((IceRepository registry select: [ :e | e name includesSubstring: 'Moose' ])
	flatCollect: [ :e | e workingCopy packageNames collect: [ :s | s asPackageIfAbsent: [ nil ] ] ]) reject: #isNil.

Chanel perfume: packages
```

It is also possible to run only some cleaners selecting them manually.

```Smalltalk
Chanel perfume: packages using: { ChanelTestEqualityCleaner . ChanelProtocolsCleaner  }.
```

You can find the full list of cleaners running `ChanelAbstractCleaner cleaners asArray`.

When you do not select the cleaners, only the default ones run. You can find them running `ChanelAbstractCleaner defaultCleaners asArray`. The others are described in the [documentation](resources/doc/documentation.md#default-cleaners).

A last parameter interesting to configure is the minimal Pharo version on which the project should work.
*Chanel* contains cleaners that are using methods introduced only recent versions of Pharo. 
Thus, to avoid to break projects running on older version of Pharo it is possible to define the minimal Pharo version on which the project should run.

```Smalltalk
Chanel perfume: packages forPharo: 6.

Chanel perfume: packages using: { ChanelTestEqualityCleaner . ChanelProtocolsCleaner  } forPharo: 6.
```

> You can open playgrounds containing those snippets via the world menu once the project is installed.

> **WARNING**: Some cleaning are making sense in most cases but might cause troubles in some edge cases. Please, read the documentation to see the list of possible problems it might introduce.
>
> *Chanel* changes the code of the image directly. Commit your changes before you run it, and read the diff before you commit the cleanings.

## Clean a project with an AI agent

The skill [clean-with-chanel](skills/clean-with-chanel/SKILL.md) explains to an AI agent how to clean a project with *Chanel*. The agent runs the cleaners by groups, checks the changes that can alter the behavior of your code, and gives you a report.

To install it, copy the folder `skills/clean-with-chanel` to the skills folder of your agent, such as `~/.claude/skills` for Claude Code. The agent needs a way to run code in your Pharo image, such as an MCP server for Pharo or the command line.

Then ask for example: "Clean the packages of MyProject with Chanel".

## Documentation

Find the full documentation [Here](resources/doc/documentation.md).

## Version management 

This project use semantic versioning to define the releases. This means that each stable release of the project will be assigned a version number of the form `vX.Y.Z`. 

- **X** defines the major version number
- **Y** defines the minor version number 
- **Z** defines the patch version number

When a release contains only bug fixes, the patch number increases. When the release contains new features that are backward compatible, the minor version increases. When the release contains breaking changes, the major version increases. 

Thus, it should be safe to depend on a fixed major version and moving minor version of this project.

## Smalltalk versions compatibility

| Version 	| Compatible Pharo versions 		|
|-------------	|---------------------------	|
| 1.x.x       	| Pharo 70, 80, 90, 10, 11		|
| 2.x.x       	| Pharo 90, 10, 11, 12, 13, 14, 15		|
| 3.x.x       	| Pharo 90, 10, 11, 12, 13, 14, 15		|

## Contact

If you have any questions or problems do not hesitate to open an issue or contact cyril (a) ferlicot.fr
