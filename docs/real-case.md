# A real case

[pharo-project/pharo#20669](https://github.com/pharo-project/pharo/issues/20669):
`MCStWriterTest>>#testMethodDefinition` fails now and then on the CI of Pharo.
The author of the issue found the cause. `MCPatchTest` installs the method
`MCMockClassA>>#one` again, and its time stamp becomes `'nil'` when no earlier
test has read the stamps.

This page says what TestOrder finds when it gets only a failing run and the name
of the victim. All of it was measured on 22 and 23 December 2026, on macOS arm64, with
the image `Pharo15.0-SNAPSHOT.build.319.sha.7692322202.arch.64bit.zip` of
<https://files.pharo.org/image/150/>.

## The runs of the CI

The issue names four builds of pull requests that failed. Their consoles and
their JUnit reports give the exact order of all the packages and all the tests.
Tests that the image of build 319 does not have were left out: at most 37 tests
of a run, and none before the victim. Each of the four builds left a report for
every package.

The victim alone passes. Each of the four orders, up to the victim, makes it
fail in the same way, each time that it is replayed. So the failure can be seen
outside the CI. It is the same in the images that the four builds made:

| Build | Tests up to the victim | Culprit that TestOrder finds |
| --- | --- | --- |
| PR-20598, build 3 | 4179 | `MCWorkingCopyTest>>#testRepeatedMerge` |
| PR-20600, build 2 | 4112 | `MCPackageTest>>#testUnload` |
| PR-20660, build 1 | 4157 | `MCWorkingCopyTest>>#testRepeatedMerge` |
| PR-20665, build 1 | 4197 | `MCWorkingCopyTest>>#testRepeatedMerge` |

One earlier test is enough in each case. The change that decides is the one of
the issue, the stamp of `MCMockClassA>>#one`. But the culprit is another test:
in all four builds, `MCPatchTest` runs *after* the victim, so it cannot be the
one that broke these builds. Several tests of Monticello do the same damage.

## An order in which `MCPatchTest` comes first

To get the case of the issue itself, an order of whole packages was searched in
which `MCPatchTest` runs before the victim and the victim fails. The packages
stayed in the order of PR-20660, build 1. The classes inside each package were
sorted by name and then shuffled, with the seeds 1 to 48:

```smalltalk
TOOrder suites: (run order suites collect: [ :suite |
	| random names |
	random := Random seed: seed.
	names := suite classNames asArray sorted shuffledBy: random.
	suite withTests: (names flatCollect: [ :name |
		suite tests select: [ :each | each className = name ] ]) ])
```

Each order was replayed once, up to the victim. 12 of the 48 orders made the
victim fail. `MCPatchTest` ran before the victim in 25 of them, and in 6 of the
12 that failed.

The first one that failed, with the seed 3, was given to TestOrder without any
hint. It has 4179 tests in 29 packages up to the victim. This is a part of the
report:

```
The victim fails when `MCPatchTest>>#testPatchContents` runs before it.

With this list, the victim failed in the same way 10 of 10 times.

- Without `MCPatchTest>>#testPatchContents`, the victim passed 10 of 10 times.

After `MCPatchTest>>#testPatchContents`, 7 things in the image are not as they are without it.

This decides. When only this is undone, right before the victim, the victim passed 10 of 10 times:

- MCMockClassA>>#one: the time stamp "2026-12-22T17:48:13.290756+01:00" became "nil"
```

This is the cause that the issue gives.

The number of differences can also be 6. One of them is the table of the new
symbols of the image. The garbage collector empties it at any time, so it does not
differ in each run.

An order can hold several culprits, and TestOrder names one that is enough. The
order with the seed 14 also has `MCPatchTest` before the victim, and there the
answer is `MCWorkingCopyTest>>#testRepeatedMerge`, with the same stamp.

## Why it is rare

The report also names tests that hide the failure. With one of these right
before the victim, the victim passes:

- `MCFileInTest>>#testStWriter`
- `MCMczInstallerTest>>#testInstallFromFile`
- `MCMczInstallerTest>>#testInstallFromStream`

Two pairs of tests do the same, when they run one after the other there:

- `MCStWriterTest>>#testInitializerDefinition` and then
  `MCPackageTest>>#testUnloadWithAdditionalTracking`
- `MCSerializationTest>>#testStSerialization` and then
  `MCPackageTest>>#testUnload`

Each of these five answers was replayed ten times, and the victim passed each time.
TestOrder tried the tests of all the 267 packages of the run. In this place it
stopped at the first five answers, which is its limit when no other is given. When
the tests of a package run before the list instead, none of them hides the
failure.

So the victim fails only when a culprit runs before it and nothing repairs the
stamp in between.

## The proposed fix

The pull request
[#20676](https://github.com/pharo-project/pharo/pull/20676) reads the stamps
before the load. The snippet of the report was run five times in each of these
images, each time in a fresh copy:

| Image | Result |
| --- | --- |
| The stock image | fails 5 of 5 times |
| The stock image, with the two methods of the pull request compiled again without a change | fails 5 of 5 times |
| The stock image, with the change of the pull request | passes 5 of 5 times |

The whole orders were replayed too, up to the victim: the four of the CI, and
the two with the seeds 3 and 14. With the change of the pull request, the victim
passes in all six, 3 of 3 times each. So the change also repairs the failures
whose culprit is not `MCPatchTest`.

## Do it again

In a copy of the image above, this fails:

```smalltalk
| order |
order := TOOrder suites: { TOSuite named: 'Monticello-Tests' tests: {
	TOTest className: 'MCPatchTest' selector: 'testPatchContents'.
	TOTest className: 'MCStWriterTest' selector: 'testMethodDefinition' } }.
(TOOracle on: (TOReplayer image: 'Pharo.image' asFileReference)) verdictOf: order
```

Use the virtual machine of Pharo 15 with this image: see `vm:` in `TOReplayer`.
