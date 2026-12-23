# Runs

A run says which tests ran, in which order, and what each of them did. It is
where TestOrder starts.

## An order is a list, not a seed

A seed gives an order only together with the exact set of tests. Leave out one
test, and the same seed puts the others in another order. So a run holds the
list itself. The seed is written next to it, for the reader only.

## Record a run

In copies of an image, which is not changed:

```smalltalk
recorder := TORecorder on: (TOReplayer image: 'My.image' asFileReference).
run := recorder runPackages: #( 'My-Tests' 'Other-.*' ).
run writeTo: 'all.run' asFileReference
```

`runSuite:` takes a suite in place of the packages, in the order that the suite
gives to its tests, and `runOrder:` takes an order. The tests of one suite share
their resources, which are reset when the suite ends.

A copy asks the class of a test to build the test again. So a suite cannot hold a
test that its class does not build, such as a parametrized test with a value of
your own. Two parameters can print the same text, so `runSuite:` does not trust
the name of a test. It compares what the tests hold. It also compares which
objects are one and the same: a test that holds one object twice is not the test
that holds two objects with the same contents. When no test of the class
holds the same, it signals an error that names the test, and runs nothing.

The class can keep its parameters in a registry, and the parameters can hold this
registry. It then holds the parameters of your suite and those of the suite that
TestOrder builds to compare. TestOrder accepts two of them as the same parameter
only when the class makes a new one for each suite. To know this, it builds the
suite of the class once more.

A suite can hold two instances of one test, or one instance twice. This is not
the same, because a test can keep something in its instance. The run says which of
the two it was, and each replay does the same.

When the time is over or the image stops, the run holds only the tests that
began, and `interruption` says what happened. The last test has no result then.
The tests that failed before keep their failure, with the statement. TestOrder
reads the text of these statements in another copy. When a method was compiled
during the run, the other copy has another text for it. The failure then has no
statement, and only the class of its exception is compared.

First a copy lists the tests of the packages. The time limit holds for this copy
too. When the list is not complete, `runPackages:` signals an error, and there is
no run.

In the image that you work in:

```smalltalk
(TORecorder on: TOThisImage new) runPackages: #( 'My-Tests' )
```

What the tests change then stays changed in this image.

The order inside a package is the one that the command `test` of the image uses.
TestOrder asks the image for it, because it is not the same in all versions of
Pharo.

## Read a run of the CI of Pharo

```smalltalk
console := TOConsoleReader readFrom: 'consoleText' asFileReference.
reports := TOJUnitReader readFrom: 'reports' asFileReference.
recorder := TORecorder on: (TOReplayer image: 'Pharo.image' asFileReference).
recorder deprecationsAsErrors: console deprecationsAsErrors.
run := recorder runFromConsole: console reports: reports.
recorder missing
```

- **The console** has the packages in their order, and their seeds. Several
  platforms write in one console. All the packages of one platform have the same
  seed, so TestOrder tells them apart. It takes the run with the most packages.
  `seed:` chooses another one.
- **The JUnit reports** have the order of the tests inside each package, and
  their results. Give `nil` when you do not have them: the image then says how
  it orders the tests of each package. A report writes the name of a test after
  the test ran, and some tests change their name while they run. So TestOrder
  finds a test by its class, its selector and its place among those with the
  same selector. A build can fail to write the report of a package. The package
  stays in the run, in the order that the image gives to its tests and without
  results, and `packagesWithoutReport` names it. A package can also run twice in
  a build. It then stays in both places, but the second report took the place of
  the first one. So the tests have their results in the last place only.
- Without the console, `runFromReports:` orders the packages by the time of day
  in the reports. This is wrong for a run that goes past midnight.

A report that was cut, also before its first test, or a file that is no report,
is an error that names the file. Take the file away to go on without it: the
image then gives the order of the tests of this package, as above.

`missing` answers the packages and the tests that the image does not have. This
happens when the build had other code than the image. They are left out of the
run.

A Jenkins server deletes old builds. Save the console and the reports first.

## What the seed of the console says

The runner of Pharo prints a line for each package:

```
Beginning to run tests of Collections-Tests with random seed 3975325333787923
```

In Pharo 14 and 15, this seed does not decide the order of the tests. `HDReport`
shuffles a copy of the packages and then uses the first collection, and
`HDTestReport` runs the tests of a package without shuffling them. The order
comes from the image: two builds of the same code can have different orders,
and the platforms of one build have the same order with different seeds. This is
one more reason to keep the list.

## The file

The file is text. Each line is a word and its fields, with tabs between them:

```
test-order-run	1
origin	recorded by running the tests
image	Pharo-14.0.0+...
vm	...
option	deprecations-as-errors
suite	Collections-Tests	42
resource	MyResource
test	SetTest	SetTest	testAdd	1	testAdd	passed	3
test	SetTest	SetTest	testBad	1	testBad	failed	5	TestFailure	SetTest>>#testBad: self assert: false	Assertion failed
```

- `interrupted` comes after `vm`, only when the run stopped before its end. It says
  why.
- `suite` has a name and a seed, if there is one. The tests under it belong to
  it.
- `resource` is a resource class that a test of the suite used. It is there to
  be read. A replay asks the tests for their resources.
- `test` has the class that builds the test, the class of the test, its
  selector, its place among the tests with this class and selector, its name in
  a report, its result and its time in milliseconds. A failure adds the class of
  the exception, the statement of the test that failed, and the text.
- `build` comes after a test only when the suite had several instances of this
  test. `build	2` says that the test above is the second instance. The same test
  with the same number is the same instance, which runs again. A report writes it
  as `SetTest>>#testAdd (instance 2)`.

The place is there for parametrized tests, which give several tests with one
selector. In a field, a percent sign, a tab and the ends of lines are written
`%25`, `%09`, `%0A` and `%0D`.

The result is empty when it is not known.

A line that is not complete, or that begins with another word, is an error that
names the line and the reason. TestOrder leaves no line out, because that would
change the order.

`writeTo:` replaces an older run, but no other file. It replaces a file only when
the whole first line is the one above. It never writes a file whose name ends in
`.image`, `.changes` or `.sources`.
