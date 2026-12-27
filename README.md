# TestOrder

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-test-order/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-test-order/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

TestOrder explains an SUnit test that fails only after other tests, or only
sometimes.

**After other tests.** Give it a run of tests in which one test, the *victim*,
fails. It answers:

- the shortest list it can find of earlier tests that make the victim fail;
- the same list without the *culprit*, with which the victim passes;
- what the culprit left changed in the image, and which of these changes makes
  the victim fail;
- code that reproduces the failure in an image without TestOrder.

**Only sometimes.** Give it the name of the test. It changes one thing around the
test at a time, such as the clock, the garbage collector, a file, a port or the
network, and answers:

- which of them decides, and at which statement;
- how this happens in real life, and the usual repair;
- code that makes the test fail each time in an image without TestOrder.

It can also take whole packages whose tests pass, and list the tests that depend on
such a thing, before they fail.

It replays the tests many times, each time in a fresh copy of your image. It
never changes your image.

## Load it

```smalltalk
Metacello new
	baseline: 'TestOrder';
	repository: 'github://Gabriel-Darbord/pharo-test-order:main/src';
	load
```

TestOrder works on macOS, Linux and Windows.

## An example: after other tests

The group `Planted` has small tests that fail on purpose, to try the tool. In
an image that you can lose, load it and save the image, because TestOrder
copies the saved file:

```smalltalk
Metacello new
	baseline: 'TestOrder';
	repository: 'github://Gabriel-Darbord/pharo-test-order:main/src';
	load: #( 'Core' 'Planted' ).
Smalltalk snapshot: true andQuit: false
```

When that is done, run the next code on its own. A copy of the image goes on
with the code that was running when the image was saved, so do not put the two
parts together. This code runs three tests in a given order, and asks why the
last one fails:

```smalltalk
| replayer order run investigation |
replayer := TOReplayer image: Smalltalk imageFile asFileReference.
replayer workers: 4.
order := TOOrder suites: { TOSuite named: 'Planted' tests: {
	TOTest className: 'TOPlantedOneCulpritTest' selector: 'testAddsNumbers'.
	TOTest className: 'TOPlantedOneCulpritTest' selector: 'testLeavesMark'.
	TOTest className: 'TOPlantedOneCulpritTest' selector: 'testNeedsNoMark' } }.
run := (TORecorder on: replayer) runOrder: order.
investigation := TOInvestigation
	run: run
	victim: 'TOPlantedOneCulpritTest>>#testNeedsNoMark'
	replayer: replayer.
investigation investigate.
(TOReport on: investigation) contents
```

This takes less than a minute. A part of the report:

```
The victim fails when `TOPlantedOneCulpritTest>>#testLeavesMark` runs before it.

With this list, the victim failed in the same way 10 of 10 times.

- Without `TOPlantedOneCulpritTest>>#testLeavesMark`, the victim passed 10 of 10 times.

This decides. When only this is undone, right before the victim, the victim passed 10 of 10 times:

- The variable TOPlantedOneCulpritTest>>Mark: the value "nil" became "'left by a test'"
```

`runPackages:` records whole packages in the order that the image gives them:
see [Runs](docs/runs.md).

The same work from a shell, for packages of your own:

```sh
pharo Tools.image testorder record --image My.image --packages 'My-.*' --run all.run
pharo Tools.image testorder find --image My.image --run all.run --victim 'FooTest>>#testBar' --workers 4
```

`Tools.image` is an image that has TestOrder, and `My.image` is the one to
explain. It does not need TestOrder. In Pharo 13, write `clap testorder` in
place of `testorder`.

## An example: only sometimes

In the same image, `TOPlantedMidnightTest>>#testNear` passes. It asks for the date
two times, so it fails when a new day begins between the two:

```smalltalk
| replayer search |
replayer := TOReplayer image: Smalltalk imageFile asFileReference.
replayer workers: 2.
search := TOCauseSearch
	test: (TOTest named: 'TOPlantedMidnightTest>>#testNear')
	replayer: replayer.
search search.
(TOCauseReport on: search) contents
```

This takes about a minute. A part of the report:

```
The test depends on the start of a new day between two steps. The day 2027-01-01 begins right before the step 2. With this, it failed in the same way 10 of 10 times. Without it, it passed 10 of 10 times.

- Failure: TestFailure, `Got 31 December 2026 instead of 1 January 2027.`
- Assertion: `TOPlantedMidnightTest>>#testNear: self assert: Date today equals: Date today`

**The usual repair.** Read the date and the time once, with `DateAndTime now`, and take both from this value.
```

From a shell, for one test and for whole packages of your own:

```sh
pharo Tools.image testorder cause --image My.image --test 'FooTest>>#testBar'
pharo Tools.image testorder shake --image My.image --packages 'My-.*' --report shake.md
```

## What it does not cover

- A failure that depends on the order in which processes run. When nothing else
  decides, the report shows how to go on with
  [Interleavings](https://github.com/Gabriel-Darbord/pharo-interleavings).
- A cause that [this page](docs/causes.md) does not list, or two causes at once.
  "Nothing found" is no proof that a test is stable.
- A proof that the list is the shortest one possible. TestOrder checks that no
  single test can be left out of the list.
- What tests write outside the image. Each copy has its own home folder and its
  own folder for temporary files, but a test that writes at a fixed place on
  the disk writes there each time.

## Documentation

- [How it works](docs/how-it-works.md): the steps, the verdicts, and what each
  answer means
- [Runs](docs/runs.md): record a run, or read one from the CI of Pharo
- [What makes a test fail only sometimes](docs/causes.md): what is changed around a
  test, and why
- [Command line](docs/command-line.md): the subcommands and their options
- [A real case](docs/real-case.md): a test of Monticello that fails now and
  then on the CI of Pharo
- [Real cases of tests that fail only sometimes](docs/flaky-cases.md): ten flaky tests of
  Pharo, and what TestOrder finds in whole packages
- [Developing TestOrder](docs/developing.md): the packages, the tests and the
  planted cases
- [Changelog](CHANGELOG.md)

## License

[MIT](LICENSE)
