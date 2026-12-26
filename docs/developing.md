# Developing TestOrder

## Packages

| Package | Contents |
| --- | --- |
| `TestOrder` | The tool. Its tags follow the steps: `Orders`, `Record`, `Replay`, `Search`, `Explain`, `Causes` and `Use`. |
| `TestOrder-Planted`, `TestOrder-Planted-Elsewhere` | The planted cases of an order. |
| `TestOrder-Flaky` | The planted cases of what is around a test. |
| `TestOrder-Tests` | The tests. The tag `Images` has the ones that start images, and `Models` the others. |

The baseline has the groups `Core`, `Planted`, `Tests` and `default`, which is
`Core`.

## The planted cases

A planted case is a small test class whose victim, culprit and right answer are
written in the class comment. There is one for each kind of failure: one
culprit, two culprits that are both needed, two of which one is enough, a test
that hides the failure, a shared resource, a parametrized test, a test with two
parameters that have the same name, a culprit that is skipped, two instances of a
test, one instance that runs twice, a culprit in another package, a subscription that stays, two subscriptions of which one
decides, a victim that fails alone at one statement and after a culprit at another
one with the same text, a victim that fails at random, a victim that fails alone,
a run that hangs, a change far inside a value, a string in the place of a symbol,
a resource that cleans what the culprit leaves, but too early, a victim that fails in a process that it starts,
and a victim that should fail and passes. Four more classes are for the tests of
the recorder and of the command: parameters that hold one object twice or two
alike objects, parameters in a registry that they hold, a test that compiles the
method of another one, and a victim that fails in a replay only.

Their victims fail on purpose, and one of their tests never ends. So run
`TestOrder-Tests`, which replays them in copies, and not the planted packages.

In `TestOrder-Flaky`, each class is for one thing that can be changed. `testNear`
depends on it in the test itself, and `testDeep` in the code that it runs, which
is in `TOPlantedLibrary`. `testNearTwin` and `testDeepTwin` use the same thing
correctly. `TOPlantedCausesTest` checks that `shake` names the right cause for the
first two, with code that shows it, and nothing for the twins. The tests of
`TOPlantedVariableTest` need the variable `PLANTED_FOLDERS`, which `TOPlantedImage`
sets.

## A new kind of change

A kind is a subclass of `TOChange`, named in `TOChange class>>kinds`. The class
side chooses the changes to try from what the test asked for, which a `TOSight`
holds. The instance side has the texts of the report, the control and the
selector of the method of `TOChangeScript` that makes the change. Add a class with
two planted tests and their twins, a test in `TOPlantedCausesTest`, and a line in
[What makes a test fail only sometimes](causes.md).

## The tests

```smalltalk
Metacello new
	baseline: 'TestOrder';
	repository: 'tonel:///path/to/pharo-test-order/src';
	load: 'Tests'
```

The tests that start images copy the image file on the disk and load the planted
cases of the running image in the copy. Two variables of the environment change
what they do:

- `TESTORDER_WORKERS`: how many images may run at once.
- `TESTORDER_REPETITIONS`: how many times each planted case of an order is solved. An
  answer must be right each time.

`TOExhaustiveSearchTest` checks the search without trusting it. It tries every
sublist of small lists, in the order of the list, and checks two things: the
list that the tool gives fails, and no list with one test fewer taken from it
does. It does this for many models in memory, whose rules are random, and for
planted cases in real images.

## The code that runs in a copy

`TOImageScript` and its subclass `TOChangeScript`, which makes the changes, are not
loaded in a copy. `TOScriptWriter` writes each of their
methods as a block, so their instance side has rules: no instance variables, no
`super`, `self` only to call its own methods, an answer only as the last
statement, four arguments at most, and nothing that a stock image of a supported
version does not have. `TOScriptWriterTest` checks the rules that can be
checked, and `TOBrokenScript` breaks each of them on purpose.

## Critiques that stay

Run the critiques of Pharo on all the packages before a change is merged. These
kinds stay, for these reasons:

- In `TOImageScript` and `TOChangeScript`: globals read with `Smalltalk globals`, because a script
  has no class to ask for an environment; `isKindOf:`, `perform:` and
  `instVarNamed:`, because it meets foreign objects and several versions of
  Pharo; `== nil`, because an unknown object must not receive a message;
  `methodDict`, because reading a method in another way can change the image; no
  guard clause, because an answer in the middle of a method cannot be written as
  a block; `do:` with several actions in its block; many methods, because the
  code of a copy is one class.
- In `TOChangeScript`: a comma that puts a line of source together, because a stream
  would hide the line.
- In `TOBrokenScript`: everything, because it breaks the rules on purpose.
- In `TOWrappedMethod`: `methodDict`, because it takes the place of methods, as a
  coverage tool does.
- In the planted packages: test classes outside a package named `-Tests`,
  because these tests fail by design and must not run with the others; and
  `= true`, because the variable can be `nil`; and a variable that only one value
  is given to, because the value is a mark that a test leaves. In `TestOrder-Flaky` also
  temporaries that `ensure:` reads before they have a value, as in the tests that
  they stand for.
- Long or complex methods, where one loop reads lines of a file or runs copies
  side by side; many arguments, where a test has several parts that name it; many
  variables, where an investigation keeps what each of its steps found and a log
  what each kind of line says; many methods in `TOCauseSearch`, one for each step of the
  search; `do:` with `add:`, where a filter or a group comes between the two; and one short comma in a loop, which a stream
  would not make clearer.
- `isKindOf:` in `TORecorder`, because a suite can hold tests and other suites.
- `== nil` in `TOComparison`, because an unknown object must not receive a message
  there either.
- `TOWatch` does not define the texts that `TOChange` asks for, because it only
  watches and is never in a report. The reports have `writeTitle`, `writeAnswer` and
  `writeRun` without a method above them, because only their own `writeOn:` sends them.
- `TOSight>>temporaryNames` is said to change a collection while it goes through it. It only
  reads it twice. `defaultTimeLimit` and `secondLine` are in the protocol that fits their
  use, and not in the one that Pharo proposes.
- `BaselineOfTestOrder` is not referenced, and `specification` is on the
  subcommands of `TOCommand` only.

## Continuous integration

`ci.yml` runs the tests on each stable version of Pharo that the badge of the
README names. The job `All jobs passed` is the one to require. `optional.yml`
runs them on the development version, which a change in Pharo can break.

smalltalkCI does not run Pharo on Windows. So `ci.yml` has one more job, which
gets Pharo from files.pharo.org and runs, on Windows, the tests that start copies
of an image: `TOImageCopyTest`, `TOReplayerTest`, `TORecorderTest`,
`TOCommandTest` and `TOOutputFileTest`. It also runs the planted cases of a port and of
the clock of the files, because Windows does these two in its own way.

Both measure the coverage of `TestOrder`. For this, smalltalkCI puts an object
of its own in the place of each method until the method runs. Code that reads
methods, such as `TOScriptWriter`, must work with these objects too. They are not
there when you run the tests in your image.
