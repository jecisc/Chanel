# Documentation

This page will list the cleanings produced by Chanel and explain the possible cases where cleanings should not be applied.

- [Documentation](#documentation)
  * [Quick start](#quick-start)
  * [Default cleaners](#default-cleaners)
  * [Ignore methods](#ignore-methods)
  * [What to know before a cleaning](#what-to-know-before-a-cleaning)
  * [Clean by groups and get a report](#clean-by-groups-and-get-a-report)
  * [List the manual checks](#list-the-manual-checks)
  * [Logging changes](#logging-changes)
  * [Cleaners descriptions](#cleaners-descriptions)
    + [Tests equality](#tests-equality)
    + [Clean protocols](#clean-protocols)
    + [Protocols of overrides](#protocols-of-overrides)
    + [Nil conditional simplifications](#nil-conditional-simplifications)
    + [Empty conditional simplifications](#empty-conditional-simplifications)
    + [Exists conditional simplifications](#exists-conditional-simplifications)
    + [Cut conditionals branches](#cut-conditionals-branches)
    + [Methods with alias unification](#methods-with-alias-unification)
    + [Test case names](#test-case-names)
    + [Ensure right super are call](#ensure-right-super-are-call)
    + [Remove nil assignments in initialization](#remove-nil-assignments-in-initialization)
    + [Remove methods only calling super](#remove-methods-only-calling-super)
    + [Remove unread temporaries](#remove-unread-temporaries)
    + [Remove unused variables](#remove-unused-variables)
    + [Remove duplicated methods from traits](#remove-duplicated-methods-from-traits)
    + [Remove methods with equivalent in super classes.](#remove-methods-with-equivalent-in-super-classes)
    + [Categorize unclassified methods](#categorize-unclassified-methods)
    + [Empty assertions](#empty-assertions)
    + [Remove useless nodes from AST](#remove-useless-nodes-from-ast)
    + [Remove unnecessary returns of self](#remove-unnecessary-returns-of-self)
    + [Remove unecessary assignments](#remove-unecessary-assignments)
    + [Nil equality cleaner](#nil-equality-cleaner)
    + [Remove unecessary not](#remove-unecessary-not)
    + [Fused messages](#fused-messages)
    + [Creation of collections](#creation-of-collections)
    + [Extract return from conditionals](#extract-return-from-conditionals)
    + [Extract assignations from conditionals](#extract-assignations-from-conditionals)
    + [Minimum and maximum](#minimum-and-maximum)
    + [Condense sources](#condense-sources)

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

You can find the full list of cleaners running `ChanelAbstractCleaner cleaners asArray`. Some of them run only if you select them: see [Default cleaners](#default-cleaners).

A last parameter interesting to configure is the minimal Pharo version on which the project should work.
*Chanel* contains cleaners that are using methods introduced only recent versions of Pharo. 
Thus, to avoid to break projects running on older version of Pharo it is possible to define the minimal Pharo version on which the project should run.

```Smalltalk
Chanel perfume: packages forPharo: 6.

Chanel perfume: packages using: { ChanelTestEqualityCleaner . ChanelProtocolsCleaner  } forPharo: 6.
```

> You can open playgrounds containing those snippets via the world menu once the project is installed.

## Default cleaners

When you do not select the cleaners, *Chanel* runs only the default ones. You can find them running `ChanelAbstractCleaner defaultCleaners asArray`.

A cleaner is not in this list when its changes are not interesting for most projects. Currently, the only one is `ChanelCondenseMethodsCleaner`, because it changes only the layout of the methods. See [Condense sources](#condense-sources).

To run a cleaner that is not a default one, select it:

```Smalltalk
Chanel perfume: packages using: { ChanelCondenseMethodsCleaner }.
```

Or add it to the default ones:

```Smalltalk
Chanel perfume: packages using: (ChanelAbstractCleaner defaultCleaners copyWith: ChanelCondenseMethodsCleaner).
```

If you write a cleaner that should run only when it is selected, override `#isEnabledByDefault` on its class side to return `false`.

## Ignore methods

A pragma protects a method from the cleanings. Use it when the code is written this way on purpose, for example in a test of the pattern that a cleaner replaces.

`ignoreChanel` protects the method from all the cleaners:

```Smalltalk
testNotNil
	"I test #notNil, so it should not become #isNotNil."

	<ignoreChanel>
	self assert: Object new notNil
```

`ignoreChanelCleaners:` protects it only from the cleaners you name. The other cleaners still clean the method:

```Smalltalk
initialize

	<ignoreChanelCleaners: #( ChanelProtocolsCleaner ChanelEnsureSuperIsCalledCleaner )>
	self reset
```

These pragmas protect only the method they are in:
- To keep an unused variable, use the pragmas of [Remove unused variables](#remove-unused-variables).
- To keep the name of a test case, do not run `ChanelTestCaseNameCleaner`.

## What to know before a cleaning

- *Chanel* changes the code of the image directly. Commit your changes before you run it, then read the diff of what it did before you commit.
- *Chanel* cleans the methods of the packages you give. This includes the extensions they add to classes of other packages, but not the extensions that other packages add to their classes. Some cleaners ignore all the extensions. In that case, it is in their conditions.
- When a cleaner rewrites a method, the whole method is formatted with the formatter of the system. The diff can thus contain changes of layout. The methods without anything to clean keep their layout.
- The cleaners applying a list of rewrites do not change a method that calls itself on `self`. This avoids infinite loops, but it means that recursive methods are not cleaned.
- The order of the cleaners you select does not matter. *Chanel* sorts them because some of them prepare the work of others.
- *Chanel* removes the variables that no method uses. If you need one of them, protect it with a pragma before the cleaning. See [Remove unused variables](#remove-unused-variables).

## Clean by groups and get a report

Reading the diff of a large project is long. *Chanel* can run its default cleaners by groups, and return a report that lists only the changes that can alter the behavior of your code:

```Smalltalk
(Chanel perfume: packages group: #expressions forPharo: 11) contents.
```

For example:

```
ChanelNilEqualitySimplifierCleaner: 1 changed
ChanelRemoveUnecesaryNotCleaner: 2 changed
	CHECK 1, the comparison can receive Float nan: MyClass>>#isSmall
Code of the changes to check, and names of the changed methods: /path/of/the/image/chanel-expressions.txt
```

The file starts with the changes to check: their old and new code, and the old and new protocols of the methods that moved. Then it names all the methods that each cleaner changed or removed. Read these names to find a change that looks wrong, even if the report did not mark it.

If a cleaner fails, the report gives its error after `FAILED`, and the other cleaners still run. The changes that the cleaner made before its error are in the report.

Run the groups in this order, because some prepare the next ones. `ChanelAbstractCleaner groups` returns them.

| Group | What it cleans |
|---|---|
| `protocols` | Standard protocols, unclassified methods, protocols of the overrides |
| `expressions` | Aliases, negations, checks on nil and on emptiness, fused messages on collections, creation of collections |
| `tests` | Assertions, names of the test classes |
| `conditionals` | Returns, assignments and useless branches in conditionals, minimum and maximum |
| `initialization` | `super` calls and nil assignments in `initialize`, `setUp` and `tearDown` |
| `deadCode` | Unread temporaries, unused nodes, unnecessary returns of self, duplicated methods, unused variables |

If you write a default cleaner, override `#group` on its class side. Override also `#reasonToCheck:in:` if some of its changes can alter the behavior.

## List the manual checks

Some problems need a decision that *Chanel* cannot take. For example, it cannot know what the comment of a class should say. `ChanelManualChecks` lists them and changes nothing:

```Smalltalk
(ChanelManualChecks on: packages) contents.
```

For example:

```
Classes without comment (1): MyScanner
Classes at the root of their package (2): MyParser, MyScanner
Abstract methods not implemented (1): MyNode [#accept:]
```

| Check | What it lists |
|---|---|
| Classes without comment | All the classes and traits, except the test classes |
| Class comments with unknown names | The class comments that name something that is not a class, a method, a pragma, a variable or a project of the image, with these names. A word is a name if it begins with `#` or has an uppercase letter inside |
| Class comments without some of the variables | The class comments that speak about variables but miss some of them, with the missing ones |
| Class comments with variables that do not exist | The class comments that describe, in a part about variables, some that neither the class nor its superclasses have, with their names |
| Classes with the same comment | The classes whose comment is the same as the one of another class, except the test classes. It is often a copy that nobody updated |
| Packages without comment | The packages whose manifest has no comment, or only the default one of Pharo, except the baselines |
| Classes at the root of their package | The classes without a package tag, except the baselines |
| Methods beginning with is or has outside of the protocol testing | The methods such as `#isEmpty` or `#hasChildren` that return a value, with their protocol. The private methods, the helpers, the extensions, and the overrides in the protocol of the method they override are not listed |
| Methods in the protocol testing that do not return a boolean | The methods of `testing` that return a literal other than a boolean, such as a number. The overrides in the protocol of the method they override are not listed |
| Classes not marked abstract | The classes that have abstract methods, and that define one of them or have subclasses, but whose `#isAbstract` returns false |
| Methods isAbstract that are always false | The class-side methods `#isAbstract` that use `self class`. It is a metaclass there, so it is never equal to the class |
| Methods isAbstract that compare with another class | The class-side methods `#isAbstract` that compare the class with others, but not with itself. It is often left from a copy or a rename |
| Abstract methods not implemented | The classes without subclasses that do not implement some of the abstract methods they inherit, with these methods |
| Abstract methods not declared | The methods that all the direct subclasses of a class implement (two or more), but that the class does not understand. The methods that come from a trait are not listed |
| Variables used only by accessors without senders | The variables that only their own accessors use, when nothing in the image sends these accessors. Another project can still use them |

A result is not always a problem. For example, an abstract class of a framework can have no subclass in the project.

The checks of the class comments do not find all the outdated ones: a comment can be wrong and name only things that exist.

This class is in the package `Chanel-Tooling`, which holds what helps tools to use *Chanel*, such as the skills of AI agents. Load it with the group `Tooling` of the baseline. The group `Core` does not have it.

## Logging changes

By default, *Chanel* uses [TinyLogger](https://github.com/jecisc/TinyLogger) to record every changes. 

The default logger output the logs on the Transcript, STDio and in a file named `Chanel.log`.

It is possible to update the logger to use:

```Smalltalk
Chanel logger: (TinyLogger new ensureTranscriptLogger; yourself)
```

It is also possible to disable the logging:

```Smalltalk
Chanel logger: TinyLogger new
```

For more info on the logger customization, read the documentation of `TinyLogger`.

## Cleaners descriptions

This section will go over every cleaners and explain their behavior.

### Tests equality

*Cleaner:* `ChanelTestEqualityCleaner`

Chanel iterates on all the tests of the packages and clean equality assertions. 
Here is the list of rewrites it will apply:

| Original | Transformation |
| ------------- | ------------- |
| `x assert: y = z` | `x assert: y equals: z` |
| `x deny: y = z` | `x deny: y equals: z` |
| `x assert: y == z` | `x assert: y identicalTo: z` |
| `x deny: y == z` | `x deny: y identicalTo: z` |
| `x assert: y = true` | `x assert: y` |
| `x deny: y = true` | `x deny: y` |
| `x assert: y = false` | `x deny: y` |
| `x deny: y = false` | `x assert: y` |
| `x assert: y equals: true` | `x assert: y` |
| `x deny: y equals: true` | `x deny: y` |
| `x assert: y equals: false` | `x deny: y` |
| `x deny: y equals: false` | `x assert: y` |
| `x assert: y identicalTo: true` | `x assert: y` |
| `x deny: y identicalTo: true` | `x deny: y` |
| `x assert: y identicalTo: false` | `x deny: y` |
| `x deny: y identicalTo: false` | `x assert: y` |
| `x assert: y == true` | `x assert: y` |
| `x deny: y == true` | `x deny: y` |
| `x assert: y == false` | `x deny: y` |
| `x deny: y == false` | `x assert: y` |
| `x assert: (y closeTo: z)` | `x assert: y closeTo: z` |
| `x deny: (y closeTo: z)` | `x deny: y closeTo: z` |

*Conditions for the cleanings to by applied:*
- Only subclasses of TestCase are cleaned.
- Does not clean the traits in the packages.
- A pattern from the list above match.

*Warnings:*
The danger of this cleaning happens on projects working in Pharo < 7. Some of this new assertions were introduced in Pharo 7.
You can precise the minimal Pharo version on which the project should run to avoid the application of those rules.

`#assert:closeTo:` sends `#closeTo:precision:` to the value, and not `#closeTo:`. The test fails if the value is an instance of a class that only implements `#closeTo:`. The [report](#clean-by-groups-and-get-a-report) marks the changes with `CHECK` when a class like this is in the cleaned packages, or in a library that the cleaned code uses.

### Clean protocols

*Cleaner:* `ChanelProtocolsCleaner`

Channel do multiple cleanings in protocols. 

**Channel ensures that some methods are in the right protocol. For example, `#initialize` should be in `#initialization` on the instance side.**

On the class side, `#initialize` and `#reset` should be in `#'class initialization'`.

*Conditions for the cleanings to by applied:*
- Cleaned methods should not be extensions.
- Can be applied on instance and class side of traits and classes.
- The method selector need to be present in `ChanelProtocolsCleaner methodsInSpecificProtocolMap` for the instance side, or in `ChanelProtocolsCleaner classSideMethodsInSpecificProtocolMap` for the class side.

**Channel ensures that some test case methods are in the right protocol. For example, `#setUp` should be in `#running`.**

*Conditions for the cleanings to by applied:*
- Cleaned methods needs to be in a subclass of TestCase.
- Cleaned methods should not be extensions.
- Can be applied on instance and class side.
- The method selector need to be present in  `ChanelProtocolsCleaner testMethodsInSpecificProtocolMap`.

**Chanel ensure that tests are in the protocol `tests`, or in a longer one starting with `test`, such as `test - protocols`.**

*Conditions for the cleanings to by applied:*
- Cleaned methods needs to be in a subclass of TestCase.
- Cleaned methods should not be extensions.
- The method should have no argument and start with `test` or `should`.
- The protocol of the method is `test`, or does not start with `test`.

**Chanel moves the other methods of test cases from the protocols of tests to `helpers`. For example, `#assertPoint:` should not be in `tests`.**

*Conditions for the cleanings to be applied:*
- Cleaned methods need to be on the instance side of a subclass of TestCase.
- Cleaned methods should not be extensions.
- The protocol should be `test` or `tests`, alone or followed by a dash, such as `tests - layout`. It should not speak of data, fixture, help, support or utilities.
- The method is not a test. A method without argument that has `test` in its name is not moved, because it can be a disabled test, such as `#_testParse`.

**Chanel updates some protocols to follow convensions. For example it updates `#initialize-release` to `#initialization`. Find more in `ChanelProtocolsCleaner protocolsToCleanMap`.**

*Conditions for the cleanings to by applied:*
- Cleaned methods should not be extensions.
- Can be applied on instance and class side of traits and classes.
- The method protocol need to be present in  `ChanelProtocolsCleaner protocolsToCleanMap`.

*Warnings:*
This cleaning should not have any counter indication.

### Protocols of overrides

*Cleaner:* `ChanelProtocolOfOverridesCleaner`

Chanel moves a method overriding another one to the protocol of the overridden method. A method is thus in the same protocol in a whole hierarchy.

*Conditions for the cleanings to be applied:*
- Can be applied on instance and class side of classes. Does not work on traits.
- The method and the overridden method should not be extensions.
- The method should not be a test.
- The overridden method should not be deprecated, in `as yet unclassified`, or in a protocol for deprecated methods.

*Warnings:*
The overridden method can be in another project, such as `Object>>#printOn:`, and your project can have a better protocol. The [report](#clean-by-groups-and-get-a-report) marks with `CHECK` the methods of `accessing` and `testing` that were moved in this case.

If the overridden method is in a wrong protocol, its overrides follow it. For example, if `#hasChanges` is in `accessing` in the superclass and in `testing` in a subclass, it goes to `accessing` in the subclass. In that case, fix the protocol in the superclass and run the cleaner again.

### Nil conditional simplifications

*Cleaner:* `ChanelNilConditionalSimplifierCleaner`

Chanel simplifies conditionals. For example it will rewrite:

| Original | Transformation |
| ------------- | ------------- |
| `x isNil ifTrue: y` | `x ifNil: y` |
| `x isNil ifFalse: y` | `x ifNotNil: y` |
| `x isNotNil ifTrue: y` | `x ifNotNil: y` |
| `x isNotNil ifFalse: y` | `x ifNil: y` |
| `x isNil ifTrue: y ifFalse: z` | `x ifNil: y ifNotNil: z` |
| `x isNil ifFalse: y ifTrue: z` | `x ifNil: z ifNotNil: y` |
| `x isNotNil ifTrue: y ifFalse: z` | `x ifNil: z ifNotNil: y` |
| `x isNotNil ifFalse: y ifTrue: z` | `x ifNil: y ifNotNil: z` |

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- A pattern from the list above match.
- `x isNil ifTrue: y` and `x isNotNil ifFalse: y` apply only if the value of the conditional is not used. When the branch is not executed, the original returns `nil` but the replacement returns `x`. The value is considered as used if it is returned, assigned, given as an argument, or if the conditional is the last statement of a block.
- Does not apply if the application of the pattern would cause an infinit loop. For example it will **not** rewrite:

```Smalltalk
ifNotNil: aBlock
	^ self isNil ifFalse: aBlock
```

into:

```Smalltalk
ifNotNil: aBlock
	^ self ifNotNil: aBlock
```

*Warnings:*
The only danger of this cleaning happens for projects working on multiple Smalltalks

### Empty conditional simplifications

*Cleaner:* `ChanelEmptyConditionalSimplifierCleaner`

Chanel simplifies empty conditionals. For example it will rewrite:

| Original | Transformation |
| ------------- | ------------- |
| `x isEmpty ifTrue: y` | `x ifEmpty: y` |
| `x isEmpty ifFalse: y` | `x ifNotEmpty: y` |
| `x isEmpty ifTrue: y ifFalse: z` | `x ifEmpty: y ifNotEmpty: z` |
| `x isEmpty ifFalse: y ifTrue: z` | `x ifEmpty: z ifNotEmpty: y` |
| `x isNotEmpty ifTrue: y` | `x ifNotEmpty: y` |
| `x isNotEmpty ifFalse: y` | `x ifEmpty: y` |
| `x isNotEmpty ifTrue: y ifFalse: z` | `x ifEmpty: z ifNotEmpty: y` |
| `x isNotEmpty ifFalse: y ifTrue: z` | `x ifEmpty: y ifNotEmpty: z` |
| `x ifEmpty: [ true ] ifNotEmpty: [ false ]` | `x isEmpty` |
| `x ifEmpty: [ false ] ifNotEmpty: [ true ]` | `x isNotEmpty` |
| `x ifNotEmpty: [ false ] ifEmpty: [ true ]` | `x isEmpty` |
| `x ifNotEmpty: [ true ] ifEmpty: [ false ]` | `x isNotEmpty` |
| `x isEmpty ifTrue: [ true ] ifFalse: [ false ]` | `x isEmpty` |
| `x isEmpty ifTrue: [ false ] ifFalse: [ true ]` | `x isNotEmpty` |
| `x isEmpty ifFalse: [ false ] ifTrue: [ true ]` | `x isEmpty` |
| `x isEmpty ifFalse: [ true ] ifTrue: [ false ]` | `x isNotEmpty` |
| `x isNotEmpty ifTrue: [ true ] ifFalse: [ false ]` | `x isNotEmpty` |
| `x isNotEmpty ifTrue: [ false ] ifFalse: [ true ]` | `x isEmpty` |
| `x isNotEmpty ifFalse: [ false ] ifTrue: [ true ]` | `x isNotEmpty` |
| `x isNotEmpty ifFalse: [ true ] ifTrue: [ false ]` | `x isEmpty` |

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- A pattern from the list above match.
- The patterns with only one branch, such as `x isEmpty ifTrue: y`, apply only if the value of the conditional is not used. When the branch is not executed, the original returns `nil` but the replacement returns `x`. The value is considered as used if it is returned, assigned, given as an argument, or if the conditional is the last statement of a block.
- Does not apply if the application of the pattern would cause an infinit loop. For example it will **not** rewrite:

```Smalltalk
ifEmpty: aBlock
	^ self isEmpty ifTrue: aBlock
```

into:

```Smalltalk
ifEmpty: aBlock
	^ self ifEmpty: aBlock
```

*Warnings:*
This cleaner might introduce problems in two cases:
- You project works on multiple smalltalks with different APIs
- You have your own objects implementing #isEmpty or #isNotEmpty but not the conditionals, or you use a library that has some. The report marks the changes when a class like this is in the cleaned packages, or in a library that the cleaned code uses.

### Exists conditional simplifications

*Cleaner:* `ChanelExistsConditionalSimplifierCleaner`

Chanel simplifies the conditionals on the existence of a file. Here is the list of rewrites:

| Original | Transformation |
| ------------- | ------------- |
| `x exists ifTrue: [ y ]` | `x ifExists: [ y ]` |
| `x exists ifFalse: [ y ]` | `x ifAbsent: [ y ]` |
| `x exists ifTrue: [ y ] ifFalse: [ z ]` | `x ifExists: [ y ] ifAbsent: [ z ]` |
| `x exists ifFalse: [ y ] ifTrue: [ z ]` | `x ifExists: [ z ] ifAbsent: [ y ]` |

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- A pattern from the list above match.
- The arguments are blocks.
- With only one branch, nobody uses the value of the conditional. When the branch is not executed, this value is `nil` for the original and `x` for its replacement.
- Does not apply if the application of the pattern would cause an infinit loop.

*Warnings:*
This cleaning can cause trouble if the receiver understands `exists` but is not a file, such as a `LGitRepository`. The report marks the changes when a class like this is in the cleaned packages, or in a library that the cleaned code uses.

### Cut conditionals branches

*Cleaner:* `ChanelCutConditionalBranchesCleaner`

Chanel simplifies some conditionals by cutting branches. For example it will rewrite:

| Original | Transformation |
| ------------- | ------------- |
| `x ifNil: [ nil ]` | `x` |
| `x ifNil: [ nil ] ifNotNil: y` | `x ifNotNil: y` |
| `x ifNotNil: y ifNil: [ nil ]` | `x ifNotNil: y` |
| `x ifNil: nil` | `x` |
| `x ifNil: nil ifNotNil: y` | `x ifNotNil: y` |
| `x ifNotNil: y ifNil: nil` | `x ifNotNil: y` |
| `x ifTrue: [ true ] ifFalse: [ false ]` | `x` |
| `x ifTrue: [ false ] ifFalse: [ true ]` | `x not` |
| `x ifFalse: [ false ] ifTrue: [ true ]` | `x` |
| `x ifFalse: [ true ] ifTrue: [ false ]` | `x not` |
| `x ifNotNil: [ x ]` | `x` |
| `x ifNotNil: [ x ] ifNil: y` | `x ifNil: y` |
| `x ifNil: y ifNotNil: [ x ]` | `x ifNil: y` |
| `x ifEmpty: [ y ] ifNotEmpty: [ x ]` | `x ifEmpty: [ y ]` |
| `x ifNotNil: [ :e | e ] ifNil: y` | `x ifNil: y` |
| `x ifNil: y ifNotNil: [ :e | e ]` | `x ifNil: y` |
| `x ifNotEmpty: [ x ] ifEmpty: y` | `x ifEmpty: y` |
| `x ifEmpty: y ifNotEmpty: [ :e | e ]` | `x ifEmpty: y` |
| `x ifNotEmpty: [ :e | e ] ifEmpty: y` | `x ifEmpty: y` |	
| `x detect: y ifFound: [ :e | e ] ifNone: z ` | `x detect: y ifNone: z` |
| `x at: y ifPresent: [ :e | e ] ifAbsent: z ` | `x at: y ifAbsent: z` |
| `x at: y ifPresent: [ x at: y ] ifAbsent: z ` | `x at: y ifAbsent: z` |
| `x at: y ifPresent: [ :e | x at: y ] ifAbsent: z ` | `x at: y ifAbsent: z` |

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- A pattern from the list above match.
- Does not apply if the application of the pattern would cause an infinit loop.

*Warnings:*
This cleaner might introduce problems in two cases:
- Your project works on multiple Smalltalks or has objects implementing parts of the common Pharo API but not all
- The receiver is a message with side effects. For example, `stream next ifNotNil: [ stream next ]` becomes `stream next`, which reads one element instead of two.


### Methods with alias unification

*Cleaner:* `ChanelMethodAliasesCleaner`

Chanel unify the use of some methods with alias. Here is the list of rewrites:

| Original | Transformation | Reason |
| ------------- | ------------- | ------------- |
| `x notEmpty` | `x isNotEmpty` | To be coherent with `isEmpty` |
| `x notNil` | `x isNotNil` | To be coherent with `isNil` |
| `x includesAnyOf: y` | `x includesAny: y` | Previous might be deprecated |
| `x includesAllOf: y` | `x includesAll: y` | Previous is deprecated in P9 |
| `x ifNotNilDo: y` | `x ifNotNil: y` | Missleading. `Do:` is usually for iterations |
| `x ifNil: y ifNotNilDo: z` | `x ifNil: y ifNotNil: z` | Missleading. `Do:` is usually for iterations |
| `x ifNotNilDo: y ifNil: z` | `x ifNotNil: y ifNil: z` | Missleading. `Do:` is usually for iterations |

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- A pattern from the list above match.
- Does not apply if the application of the pattern would cause an infinit loop. For example it will **not** rewrite:

```Smalltalk
ifNotNil: aBlock
	^ self isNil ifFalse: aBlock
```

into:

```Smalltalk
ifNotNil: aBlock
	^ self ifNotNil: aBlock
```

*Warnings:*
The only danger of this cleaning happens for projects working on multiple Smalltalks or is a project implements ont of those methods and do something else than the ones present in Pharo.

### Test case names

*Cleaner:* `ChanelTestCaseNameCleaner`

Chanel rename each test case ending with `Tests` te end with `Test` since this is `a XXTestCase`.

*Conditions for the cleanings to by applied:*
- The class needs to be a subclass of TestCase.
- The class name needs to end with `Tests`.
- The system should not contain a class with the same name without the final `s`.

*Warnings:*
The references to the class are updated in the code, but not its name in strings or in files outside of the image, such as a CI configuration.

### Ensure right super are call

*Cleaner:* `ChanelEnsureSuperIsCalledCleaner`

**Ensure `#setUp` in TestCases always begins by `super setUp` (move it if not the first messand sent)**

*Conditions for the cleanings to by applied:*
- The class needs to be a subclass of `TestCase`.
- The method selector needs to be `setUp`.
- The method needs to send at least one message. We consider that an empty `#setUp` method was created to prevent the execution of the method it overrides.
- The first sent message needs to be different of `super setUp`.

**Ensure `#tearDown` in TestCases always ends by `super tearDown` (move it if not the last messand sent)**

*Conditions for the cleanings to by applied:*
- The class needs to be a subclass of `TestCase`.
- The method selector needs to be `tearDown`.
- The method needs to send at least one message. We consider that an empty `#tearDown` method was created to prevent the execution of the method it overrides.
- The last sent message needs to be different of `super tearDown`.

**Ensure `#initialize` on instance side always has `super initialize`**

*Conditions for the cleanings to by applied:*
- Works on any class or trait.
- The method selector needs to be `initialize`.
- The method needs to send at least one message. We consider that an empty `#initialize` method was created to prevent the execution of the method it overrides.
- None of the sent message should be `super initialize`.

*Warnings:*
A problem might happen if a super was deliberatly ignored.

### Remove nil assignments in initialization

*Cleaner:* `ChanelNilAssignationInInitializeCleaner`

Chanel removes all nil assignations in `initialize` methods because most of the time they are not needed. 

*Conditions for the cleanings to by applied:*
- The method selector needs to be `#initialize`.
- The method needs to be on the instance side. The class side `#initialize` can be executed again to reset the class, so its nil assignations are useful.
- The method should contain nil assignations.

*Warnings:*
This might be a problem in two rare cases:
- `#initialize` is called by the user to reset an instance. In that case it is recommended to create a `#reset` method.
- The assignation replaces a value set by the `#initialize` of a superclass. Without it, the variable keeps the value of the superclass.

The [report](#clean-by-groups-and-get-a-report) marks the method with `CHECK` only when it finds that one of these cases is possible: the class inherits the variable, another method can assign it before the `nil`, or a method sends `#initialize` to an object that can already have values.

### Remove methods only calling super

*Cleaner:* `ChanelMethodsOnlyCallingSuperCleaner`

Remove each methods only doing a super call. This does not remove methods with pragmas.

*Conditions for the cleanings to by applied:*
- The method should have only one message sent that is a call to the super of the same selector.
- The method should not have any pragma.
- The method should not be `#initialize` on the class side. When Pharo loads a package, it sends this message only to the classes that define the method themselves.

*Warnings:*
This might remove methods added just to add comments in a subclass. The [report](#clean-by-groups-and-get-a-report) marks the method with `CHECK`, except when its comments are also in the method of the super class or are commented-out code.

### Remove unread temporaries

*Cleaner:* `ChanelUnreadTemporaryCleaner`

Remove all temporaries that are defined but not read.

*Conditions for the cleanings to by applied:*
- The method should have at least one temporary that is never read in its scope.

The expression assigned to the temporary is kept because it can have an effect. For example, `temporary := self compute` becomes `self compute`.

*Warnings:*
This might remove methods that were intentionally created with the flaw for testing purpose.

The message left from the assignment can be without effect, such as `self name`. *Chanel* cannot know it, so the [report](#clean-by-groups-and-get-a-report) marks these methods with `CHECK`. Remove the message by hand when it only reads something.

### Remove unused variables

*Cleaner:* `ChanelUnusedVariablesCleaner`

Remove the instance variables, the class-instance variables and the shared variables that no method reads or writes.

*Conditions for the cleanings to by applied:*
- No method of the class, of its subclasses or of their extensions uses the variable, in any package of the image.
- The variable is not in a trait or in a shared pool.
- The variable is not a special slot.
- No symbol or string in the packages to clean has the name of the variable, because the variable could be used by name. The [report](#clean-by-groups-and-get-a-report) lists these variables.
- No pragma protects the variable.

*Warnings:*
A variable can be needed even if no loaded method uses it. For example, another project can use it, saved objects can have a value for it, or a test can need a class with an unused variable. Protect these variables with a pragma:

```Smalltalk
initialize

	<ignoreUnusedVariables: #( instanceVariable1 instanceVariable2 )>
	<ignoreUnusedClassVariables: #( SharedVariable )>
	super initialize
```

- `ignoreUnusedVariables:` protects the instance variables. On the class side, it protects the class-instance variables.
- `ignoreUnusedClassVariables:` protects the shared variables. It has to be on the instance side.
- The pragma can be in any method of the class that defines the variable, but it is usually in `initialize`.
- *Chanel* reads these pragmas in all the versions of Pharo. Since Pharo 12, the critiques of Pharo use them too.

### Remove duplicated methods from traits 

*Cleaner:* `ChanelDuplicatedMethodFromTraitCleaner`

If methods present on traits are duplicated in a classe or a trait using the trait, Chanel removes the duplicated version.

*Conditions for the cleanings to by applied:*
- The class or trait of the method needs to use at least on trait
- The method should have another method in the trait composition with the same name and the same AST.
- The method should not be `#initialize` on the class side. When Pharo loads a package, it sends this message only to the classes that define the method themselves.

*Warnings:*
The comments are not compared. If the removed method had its own comment, it is lost. The [report](#clean-by-groups-and-get-a-report) marks the method with `CHECK`, except when its comments are also in the method of the trait or are commented-out code.

### Remove methods with equivalent in super classes.

*Cleaner:* `ChanelRemoveMethodsWithEquivalentInSuperClassCleaner`

If a methods has an equivalent method of the same name in a super class, Chanel remove the method.

*Conditions for the cleanings to by applied:*
- Work only on instances and class side of classes. Does not work on traits.
- The superclass of the method should not be nil.
- The method should override another method in the hierarchy.
- The overriden method as the same AST than the overriding method.
- The method should not send a message to `super`. The lookup of a super send does not start at the same class in the two methods, so they are not equivalent.
- The method should not be `#initialize` on the class side. When Pharo loads a package, it sends this message only to the classes that define the method themselves.
- The method should not be `#=` or `#hash` when the class, or one between it and the super class, redefines the other one. These two methods must be redefined together.

*Warnings:*
The comments are not compared. If the removed method had its own comment, it is lost. The [report](#clean-by-groups-and-get-a-report) marks the method with `CHECK`, except when its comments are also in the method of the super class or are commented-out code.

### Categorize unclassified methods

*Cleaner:* `ChanelClassifyUnclassifiedMethodsCleaner`

Chanel try to use the system method categorizer to classify unclassified methods.

*Conditions for the cleanings to by applied:*
- Work on instances and class side of classes and traits.
- The protocol of the method needs to by `as yet unclassified`.

*Warnings:*
The system guesses the protocol, so check the result. When it does not find one, the method stays unclassified and the [report](#clean-by-groups-and-get-a-report) lists it.


### Empty assertions

*Cleaner:* `ChanelTestEmptyAssertionsCleaner`

Chanel iterates on all the tests of the packages and clean empty assertions. 
Here is the list of rewrites it will apply:

| Original | Transformation |
| ------------- | ------------- |
| `x assert: y isEmpty` | `x assertEmpty: y` |
| `x deny: y isEmpty` | `x denyEmpty: y` |
| `x assert: y isNotEmpty` | `x denyEmpty: y` |
| `x deny: y isNotEmpty` | `x assertEmpty: y` |

`#assertEmpty:` and `denyEmpty:` were added in Pharo 8 and gives better descriptions in case of failure than simple asserts.

*Conditions for the cleanings to by applied:*
- Only subclasses of TestCase are cleaned.
- Does not clean the traits in the packages.
- A pattern from the list above match.
- The minimal pharo version provided is supperior to 8.

*Warnings:*
The danger of this cleaning happens on projects working in Pharo < 8. Some of this new assertions were introduced in Pharo 8.
You can precise the minimal Pharo version on which the project should run to avoid the application of those rules.

Before Pharo 12, `#denyEmpty:` sends `#isNotEmpty` to the value, and not `#isEmpty`. The test fails if the value is an instance of a class that only implements `#isEmpty`. The [report](#clean-by-groups-and-get-a-report) marks the changes with `CHECK` when a class like this is in the cleaned packages, or in a library that the cleaned code uses.

### Remove useless nodes from AST

*Cleaner:* `ChanelRemoveUnusedNodesFromASTCleaner`

Chanel goes over all the methods in the system to remove some useless nodes.


*Conditions for the cleanings to by applied:*

A node can be useless if they are:
- A literal
- A block
- A global
- A temporary usage
- An instance variable usage
- An argument usage
- A literal array
- A dynamic array

And if none of its ancestor in the ast are:
- A return
- A message 
- A pragma
- A dynamic array
- A literal array
- An assigment

*Warnings:*
This cleaner has multiple warnings:
- This can remove literals that where here as a tag. They should be replaced by a pragma or a call to `Object>>#flag:`
- Read accesses to instance variables are removed if they are not used. In some edge cases, those accesses can be to a slot with behavior in the read access. It should be rare, but this can change the behavior of the code.
- Some dynamic arrays can be removed. In the array, message changing the state of the objects can be called. Removing them can change the behavior of the code. We still remove them because it is not a clean way to manage states changes.

### Remove unnecessary returns of self

*Cleaner:* `ChanelReturnSelfCleaner`

A method without a return already returns `self`. *Chanel* thus removes the `^ self` that ends a method. For example it will rewrite:

```Smalltalk
name: aString

	name := aString.
	^ self
```

To

```Smalltalk
name: aString

	name := aString
```

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- The `^ self` is the last statement of the method. Those in blocks are kept, because they stop the execution of the method.
- The method has other statements. A method with only `^ self` is kept, because it would look like a method to implement.
- All the other returns of the method return `self` too. If one of them returns something else, `self` is one of the answers of the method, and it is clearer to keep it.
- There is no comment after the `^ self`, because it would be lost.

*Warnings:*
This cleaning should not have any counter indication.

### Remove unecessary assignments

*Cleaner:* `ChanelRemoveAssigmentWithoutEffectCleaner`

Chanels removes assigments to itself. For example it will rewrite:

```Smalltalk
test
	| toto |
	toto := 2.
	toto := toto.
	^ toto
```

To

```Smalltalk
test
	| toto |
	toto := 2.
	^ toto
```

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- A pattern from the list above match.

*Warnings:*
This cleaning should not have any counter indication.

### Nil equality cleaner

*Cleaner:* `ChanelNilEqualitySimplifierCleaner`


Chanel replace of nil equality by #isNil or #isNotNil. Here is the list of rewrites:

| Original | Transformation | Reason |
| ------------- | ------------- | ------------- |
| `x = nil` | `x isNil` |
| `x == nil` | `x isNil` |
| `x ~= nil` | `x isNotNil` |
| `x ~~ nil` | `x isNotNil` |

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- A pattern from the list above match.
- Does not apply if the application of the pattern would cause an infinit loop. For example it will **not** rewrite:

```Smalltalk
isNil
  ^ self = nil
```

into:

```Smalltalk
isNil
  ^ self isNil
```

*Warnings:*
The only danger of this cleaning happens for projects working on multiple Smalltalks or is a project implements ont of those methods and do something else than the ones present in Pharo.

### Remove unecessary not

*Cleaner:* `ChanelRemoveUnecesaryNotCleaner`

Chanel remove some unecessary call to `not` to make code easier to read. Here is the list of rewrites:

| Original | Transformation | Reason |
| ------------- | ------------- | ------------- |
| `true not` | `false` |
| `false not` | `true` |
| `x not not` | `x` |
| `x not ifTrue: y` | `x ifFalse: y` |
| `x not ifFalse: y` | `x ifTrue: y` |
| `x not ifTrue: y1 ifFalse: z` | `x ifTrue: z ifFalse: y1` |
| `x not ifFalse: y1 ifTrue: z` | `x ifTrue: y1 ifFalse: z` |
| `x isEmpty not` | `x isNotEmpty` |
| `x isNotEmpty not` | `x isEmpty` |
| `x isNil not` | `x isNotNil` |
| `x isNotNil not` | `x isNil` |
| `x select: [:temp \| a not]` | `x reject: [:temp \| a]` |
| `x reject: [:temp \| a not]` | `x select: [:temp \| a]` |
| `(x <= y) not` | `x > y` |
| `(x < y) not` | `x >= y` |
| `(x = y) not` | `x ~= y` |
| `(x == y) not` | `x ~~ y` |
| `(x ~= y) not` | `x = y` |
| `(x ~~ y) not` | `x == y` |
| `(x >= y) not` | `x < y` |
| `(x > y) not` | `x <= y` |
| `[ a not] whileTrue: y` | `[ a] whileFalse: y` |
| `[ a not] whileFalse: y` | `[ a] whileTrue: y` |
| `[ a not] whileTrue` | `[ a] whileFalse` |
| `[ a not] whileFalse` | `[ a] whileTrue` |
| `self assert: x not` | `self deny: x` |
| `self deny: x not` | `self assert: x` |
| `self assert: x equals: y not` | `self deny: x equals: y` |
| `self assert: x not equals: y` | `self deny: x equals: y` |
| `self deny: x equals: y not` | `self assert: x equals: y` |
| `self deny: x not equals: y` | `self assert: x equals: y` |

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- A pattern from the list above match.
- `self assert:` is replaced by `self deny:` only if the class of the method understands `#deny:`. `Object` understands `#assert:` but not `#deny:`.
- Does not apply if the application of the pattern would cause an infinit loop. For example it will **not** rewrite:

```Smalltalk
>= arg
  ^(self < arg) not
```

into:

```Smalltalk
>= arg
  ^self >= arg
```

*Warnings:*
This cleaner might introduce problems in two cases:
- You have classes implementing `#isEmpty` without `#isNotEmpty` for example.
- You compare numbers that can be `Float nan`. The comparisons `<`, `<=`, `>` and `>=` with it return false, so `(x < y) not` returns true but its replacement `x >= y` returns false.

### Fused messages

*Cleaner:* `ChanelFusedMessagesCleaner`

Chanel replaces two messages on a collection by one message that does both. The code is shorter and does not build an intermediate collection anymore. Here is the list of rewrites:

| Original | Transformation |
| ------------- | ------------- |
| `(x collect: y) asSet` | `x collect: y as: Set` |
| `(x select: y) size` | `x count: y` |
| `(x detect: y ifNone: [ nil ]) isNil` | `x noneSatisfy: y` |
| `(x detect: y ifNone: [ nil ]) isNotNil` | `x anySatisfy: y` |

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- A pattern from the list above match.
- The first message is not sent to `super`, because the new message of the superclass can use a method that the class overrides.
- The last message is not in a cascade.
- Does not apply if the application of the pattern would cause an infinit loop.

*What Chanel does not replace:*
- `(x collect: y) asArray` and `(x collect: y) asOrderedCollection`. With a set, `collect:` removes the duplicates but `collect:as:` keeps them.
- `(x select: y) do: z`. `select:thenDo:` evaluates `z` during the iteration of `x`, so it fails when `z` removes elements from `x`.

*Warnings:*
This cleaning can cause trouble if:
- The collection contains `nil`. When `detect:ifNone:` finds it, `isNil` returns true, but `noneSatisfy:` returns false. The report marks these changes with `CHECK`.
- The receiver is not a real collection and does not understand the new message, such as a class that implements `select:` but not `count:`. The report marks the changes when a class like this is in the cleaned packages, or in a library that the cleaned code uses.

### Creation of collections

*Cleaner:* `ChanelCollectionCreationCleaner`

Chanel simplifies the creation of a `Set`, an `IdentitySet`, an `OrderedCollection` or a `Bag`. Here is the list of rewrites, with `Set` as example:

| Original | Transformation |
| ------------- | ------------- |
| `Set new addAll: x; yourself` | `Set withAll: x` |
| `Set new add: x; yourself` | `Set with: x` |

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- A pattern from the list above match.
- Does not apply if the application of the pattern would cause an infinit loop.

*What Chanel does not replace:*
- `Set new addAll: x` without `yourself`. It returns `x` and not the set.
- A creation with several additions, such as `Set new add: x; add: y; yourself`.

*Warnings:*
This cleaning should not have any counter indication.

### Extract return from conditionals

*Cleaner:* `ChanelExtractReturnFromAllBranchesCleaner`

In case a conditional ends with a return in all its branches, `Chanel` tries to extract it.

List of supported conditionals:
- `#ifTrue:ifFalse:` 
- `#ifFalse:ifTrue:` 
- `#ifNil:ifNotNil:` 
- `#ifNotNil:ifNil:` 
- `#ifEmpty:ifNotEmpty:` 
- `#ifNotEmpty:ifEmpty:`
-  `#ifExists:ifAbsent:`

*Conditions for the cleanings to by applied:*
- The AST node is a message.
- The node is not in a cascade.
- The node is the last node of the parent (if not, it would not be possible to compile a return at this place).
- The node selector matches a selector above.
- All arguments are blocks (none should be symbol).
- All arguments should have a return as last statement.

*Warnings:*
This cleaning should not have any counter indication.

### Extract assignations from conditionals

*Cleaner:* `ChanelExtractAssignationsFromConditionals`

In case a conditional ends with an assignation to the same variable in all its branches, `Chanel` tries to extract it.

List of supported conditionals:
- `#ifTrue:ifFalse:` 
- `#ifFalse:ifTrue:` 
- `#ifNil:ifNotNil:` 
- `#ifNotNil:ifNil:` 
- `#ifEmpty:ifNotEmpty:` 
- `#ifNotEmpty:ifEmpty:`
-  `#ifExists:ifAbsent:`

*Conditions for the cleanings to by applied:*
- The AST node is a message.
- The node is not in a cascade.
- The node selector matches a selector above.
- All arguments are blocks (none should be symbol).
- All arguments should have an assignation of the same name as last statement.

*Warnings:*
This cleaning should not have any counter indication.

### Minimum and maximum

*Cleaner:* `ChanelMinMaxCleaner`

Chanel replaces the comparisons that compute a minimum or a maximum by `min:` or `max:`. Here is the list of rewrites. The comparisons with `<=` and `>=`, and the conditionals with `ifFalse:`, are replaced in the same way:

| Original | Transformation |
| ------------- | ------------- |
| `x < y ifTrue: [ x ] ifFalse: [ y ]` | `x min: y` |
| `x < y ifTrue: [ y ] ifFalse: [ x ]` | `x max: y` |
| `x > y ifTrue: [ x ] ifFalse: [ y ]` | `x max: y` |
| `x > y ifTrue: [ y ] ifFalse: [ x ]` | `x min: y` |
| `x < y ifTrue: [ x := y ]` | `x := x max: y` |
| `x > y ifTrue: [ x := y ]` | `x := x min: y` |

*Conditions for the cleanings to by applied:*
- Can be applied on any classes and traits.
- A pattern from the list above match.
- When the branch assigns the variable, nobody uses the value of the conditional.
- The method is not named `min:` or `max:`, because the two methods could call each other without end.

*Warnings:*
This cleaning can cause trouble if:
- The values are not numbers. On a string, `min:` expects a block, and on a point it compares each coordinate. The report marks the changes when none of the values is a number of the code.
- A value has side effects, such as `stream next`. It was evaluated twice, and it is now evaluated once. The report marks these changes too.
- A value can be `Float nan`, or the two values are equal but of different classes, such as `1` and `1.0`. The result can then be the other value.

### Condense sources

*Cleaner:* `ChanelCondenseMethodsCleaner` (not run by default)

A cleaner will take care of removing the useless spaces at the end of lines and the final dots of methods.

This changes only the layout of the methods, so the cleaner runs only if you select it. See [Default cleaners](#default-cleaners).

*Conditions for the cleanings to by applied:*
- It exists a useless space at the end of a line or a final dot at the end of the method.
- *Chanel* runs in Pharo 11 or more. The cleaner does not exist in the previous versions.

*Warnings:*
This can remove final spaces at the end of a line in a String, which changes the value of the String.
