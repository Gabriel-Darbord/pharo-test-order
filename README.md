# TestOrder

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-test-order/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-test-order/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

TestOrder explains an SUnit test that fails only after other tests.

Give it a run of tests in which one test, the *victim*, fails. It answers:

- the shortest list it can find of earlier tests that make the victim fail;
- the same list without the *culprit*, with which the victim passes;
- what the culprit left changed in the image, and which of these changes makes
  the victim fail;
- code that reproduces the failure in an image without TestOrder.

It replays the tests many times, each time in a fresh copy of your image. It
never changes your image.

## Load it

```smalltalk
Metacello new
	baseline: 'TestOrder';
	repository: 'github://Gabriel-Darbord/pharo-test-order:main/src';
	load
```

TestOrder works on macOS and Linux.

## An example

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

## What it does not cover

- A failure that depends on time or on processes, and not on the order of the
  tests. TestOrder says so after the repeated replays, and stops.
- A proof that the list is the shortest one possible. TestOrder checks that no
  single test can be left out of the list.
- What tests write outside the image. Each copy has its own home folder and its
  own folder for temporary files, but a test that writes at a fixed place on
  the disk writes there each time.
- Windows.

## Documentation

- [How it works](docs/how-it-works.md): the steps, the verdicts, and what each
  answer means
- [Runs](docs/runs.md): record a run, or read one from the CI of Pharo
- [Command line](docs/command-line.md): the subcommands and their options
- [A real case](docs/real-case.md): a test of Monticello that fails now and
  then on the CI of Pharo
- [Developing TestOrder](docs/developing.md): the packages, the tests and the
  planted cases
- [Changelog](CHANGELOG.md)

## License

[MIT](LICENSE)
