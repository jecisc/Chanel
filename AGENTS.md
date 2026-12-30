# AGENTS.md

Chanel is a code cleaner for Pharo. It rewrites the methods, protocols and classes of the packages it is given. The source is in Tonel format under `src`.

## Load and test

Everything runs in a Pharo image. Load the project from a checkout with:

```smalltalk
Metacello new
	baseline: 'Chanel';
	repository: 'tonel:///absolute/path/to/Chanel/src';
	load
```

- The tests are in `Chanel-Tests`, `Chanel-Tooling-Tests` and `Chanel-Pharo11Plus-Tests`.
- The CI runs them with smalltalkCI on every supported version, from Pharo 9 to 15. A change has to work on all of them.
- `ChanelTest>>#testSmokeTest` runs Chanel on its own packages, so it changes the code of Chanel in the image. Export or commit your changes before running it, or reload the packages after. Otherwise the export can contain changes you did not make.

## Architecture

- `Chanel` is the entry point (`Chanel class>>#perfume:using:forPharo:`). It holds the packages to clean and the minimal Pharo version they have to support.
- Each subclass of `ChanelAbstractCleaner` does one kind of cleaning in `#clean`. `ChanelAbstractCleaner class>>#cleaners` finds them, so there is no list to update.
- `#requirements`, on the class side, gives the cleaners that have to run before this one. `ChanelCleanersOrderTest` tests these orders.
- `#minimalPharoVersion` and `#isAvailableForPharo:` prevent the use of an API that the cleaned project cannot have. This is the version of the cleaned project, not the one of the image.
- `#isEnabledByDefault`, on the class side, returns false for a cleaner that runs only when the user selects it.
- `ChanelMethodRewriterCleaner` is the superclass of the cleaners that only replace AST patterns. They implement `#rewriter`.
- `#group`, on the class side, returns the group in which `Chanel class>>#perfume:group:forPharo:` runs the cleaner. Each default cleaner needs one.
- `#reasonToCheck:in:`, on the class side, returns why a change can alter the behavior of the cleaned code. `ChanelReport` lists these changes. Override it when the cleaner has such edge cases.
- `Chanel-Tooling` holds what helps tools to use Chanel, such as the skills of AI agents. `ChanelManualChecks` lists what the cleaners cannot decide. The package `Chanel` must not depend on it, because the group `Core` of the baseline does not load it.
- `skills/clean-with-chanel` is the skill that users install to clean their projects with an AI agent. When you add a reason to check a change, add it to the table of this skill.

## Support of several Pharo versions

Code for some versions only goes in its own package, and the baseline loads it where it applies:

- `Chanel-Pharo9`: what Pharo 9 misses.
- `Chanel-Pharo11Plus` and `Chanel-Pharo11Plus-Tests`: cleaners that need Pharo 11.
- `ChanelAST-Pharo9To12` and `ChanelAST-Pharo13Plus`: extensions of the AST classes, whose prefix is `RB` up to Pharo 12 and `OC` since Pharo 13.

Rules for the AST:

- Do not name an `RB*` or `OC*` class of the AST in the other packages. Ask `ChanelAST` for it, for example `ChanelAST parseTreeRewriterClass`.
- `ChanelAST` and the extensions exist in both packages. Make each change in both, unless it is specific to some versions.

## Tests of a cleaner

- Add a test class for each cleaner, under `ChanelAbstractCleanerTest` or `ChanelMethodRewriterCleanerTest`. The comment of `ChanelAbstractCleanerTest` lists the special cases to test.
- `#assert:isRewrittenAs:` and `#denyIsRewritten:` compile a method in a temporary class and clean it.
- Since Pharo 14, a method with an undeclared variable does not compile. If the code to clean uses variables that are not temporaries, return their names in `#fakeVariableNames`.

## Documentation

Describe each new cleaner in `resources/doc/documentation.md`, with the problems it can cause.
