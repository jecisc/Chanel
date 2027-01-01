---
name: clean-with-chanel
description: Clean the code of Pharo packages with Chanel (protocols, nil and emptiness checks, test assertions, conditionals, initialization, dead code), then check the changes that can alter the behavior. Use when the user asks to run Chanel, or to clean, tidy or polish a Pharo project.
---

# Clean a Pharo project with Chanel

Chanel rewrites the code of packages in a Pharo image with fixed rules. Let it do the mechanical work: do not read or rewrite the methods one by one. Your work is to check the few changes that can alter the behavior, which its report marks `CHECK`.

You need a way to run code in the image of the project, such as an MCP server for Pharo or the command line: `pharo My.image eval --save "code"`.

## 1. Prepare

1. Check that the project has no uncommitted change, in the image and in its repository. Chanel changes the image directly, so the diff must hold the cleaning only.
2. Run the tests of the project, to know which ones fail before the cleaning.
3. Find the oldest Pharo version that the project supports, in its CI, its README or its baseline. Chanel does not use the messages that this version does not have.
4. Load Chanel if the image does not have it. The report needs at least the version 3.1.0. Do not add Chanel to the baseline of the project.

```smalltalk
Metacello new
	githubUser: 'jecisc' project: 'Chanel' commitish: 'v3.x.x' path: 'src';
	baseline: 'Chanel';
	onConflictUseLoaded;
	onWarningLog;
	silently;
	load: 'Core'
```

## 2. Clean one group at a time

`Chanel class>>#perfume:group:forPharo:` runs a group of cleaners and returns a report. Give it all the packages of the project, and the oldest Pharo version to support:

```smalltalk
| packages |
packages := #( 'MyProject' 'MyProject-Tests' ) collect: [ :name | name asPackage ].
(Chanel perfume: packages group: #protocols forPharo: 11) contents
```

Run the groups in this order, because some prepare the next ones:

| Group | What it cleans |
|---|---|
| `protocols` | Standard protocols, unclassified methods, protocols of the overrides |
| `expressions` | Aliases, negations, checks on nil and on emptiness, fused messages on collections, creation of collections |
| `tests` | Assertions, names of the test classes |
| `conditionals` | Returns, assignments and useless branches in conditionals, minimum and maximum |
| `initialization` | `super` calls and nil assignments in `initialize`, `setUp` and `tearDown` |
| `deadCode` | Unread temporaries, unused nodes, unnecessary returns of self, duplicated methods, unused variables |

After each group, follow step 3 and run the tests. Then the group is ready for a commit: propose it to the user.

When the user wants only some of these cleanings, run only their groups. If the project also runs on another Smalltalk, ask the user before the groups `expressions`, `tests` and `conditionals`, because it can miss the new messages.

## 3. Check the report

The report ends with the path of a file. Read this file, not the whole diff: it starts with the old and new code of the changes to check, then names the methods that each cleaner changed or removed. For each `CHECK`, keep the change or put the old code back.

| Reason in the report | Put the old code back when |
|---|---|
| does not understand the new message | The receiver can be an instance of a class listed at the end of the report |
| the collection can contain nil | The collection can contain `nil`, and the block can return true for it |
| can receive Float nan | The numbers can be `Float nan`, such as the result of a computation on data |
| the receiver was evaluated twice | The receiver changes something, such as `stream next` |
| the values can be something else than numbers | The values can be strings, points, or objects that do not understand `min:` |
| a value was evaluated twice | The value changes something, such as `stream next` |
| the super call can be missing on purpose | A comment says so, or the method of the superclass must not run |
| #initialize can be a reset | `initialize` is sent to existing objects, or nil replaces a value set by a superclass |
| the temporary can be there on purpose in a test | The unread temporary is what the test is about |
| the message left from the assignment can be without effect | Never. Remove the message if it only reads something |
| the node can be a tag, or have an effect | The literal marks the method, or its evaluation does something |
| the removed method has a comment | The comment says something that the superclass or the trait does not |
| the old protocol can fit better | The project puts its similar methods in the old protocol |

When you put code back in a method that still exists, protect the method, so that the next cleaning keeps it. Name only the cleaner of the change, because `<ignoreChanel>` stops all of them:

```smalltalk
testUnreadTemporary

	<ignoreChanelCleaners: #( ChanelUnreadTemporaryCleaner )>
	| temporary |
	temporary := 1
```

For a **removed variable**, look for its name in the repository, and ask the user if other projects or saved objects can need it. If it is needed, add it back to the class and protect it, so that the next cleaning keeps it:

```smalltalk
initialize

	<ignoreUnusedVariables: #( instanceVariable )>
	<ignoreUnusedClassVariables: #( SharedVariable )>
	super initialize
```

For a class-instance variable, put `ignoreUnusedVariables:` in a method of the class side.

These parts of the report need your decision too:

- **Renamed test class**: replace its old name in the strings and in the files of the repository, such as the CI.
- **Overrides of methods outside of the packages, left in another protocol**: the overridden method is deprecated. Look if the override is still needed.
- **Unused variables, not removed because a literal has their name**: look at how the literal is used. If the variable is used by name, protect it with the pragma. Otherwise, remove it.

The reasons behind each rule are in the [documentation of the cleaners](https://github.com/jecisc/Chanel/blob/master/resources/doc/documentation.md).

## 4. Report to the user

Give the number of changes of each group, the changes you put back and why, what you leave to their decision, and the tests before and after. Chanel changed the image only: say that the code is not committed, and save the image if it has to be kept.
