# Command line

Load TestOrder in an image and save it. This page calls it `Tools.image`. The
image to explain is given with `--image`. It can be the same file. It is copied,
never changed, and it does not need TestOrder.

```sh
pharo Tools.image testorder --help
pharo Tools.image testorder find --help
```

In Pharo 13, the command line does not find commands of this kind by itself.
Write `clap` first:

```sh
pharo Tools.image clap testorder --help
```

A relative path starts at the folder where you type the command.

On Windows, use `PharoConsole.exe`, which is next to `Pharo.exe`. A shell waits
for it and shows what it prints.

A command ends with the status 0 when it did its work. It ends with 1, and
prints the reason, when an option is wrong, when a file is missing or cannot be
read as what it should be, when `find` found no list, when `cause` found no cause,
when a run has no test, or when the run of `record` stopped before its end. The file of such a run is still written, with the tests that
began. `find` also ends with 1 when the snippet does not make the victim fail in
the same way, and so does `cause`. The report is then written and says so, and the
snippet is not written. `shake` ends with 1 when a test depends on something
around it, so that the job of a CI fails.

A subcommand replaces a file only when TestOrder wrote it, as a file of the same
kind: a run, a report or a snippet. It never replaces another file. It never
writes a file whose name ends in `.image`, `.changes` or `.sources`, whatever the
file holds: these belong to an image. Each kind has one line that is always the same, at a fixed place: the first line
of a run, the second of a snippet and the third of a report. TestOrder compares
this whole line, and does it before its work begins. So do not change it in a file
that you want to be replaced. The files of `shake --details` have the names of
tests, so they are compared as soon as the image has listed its tests, each file that
a test of the packages can have.

## Options of every subcommand

| Option | Meaning |
| --- | --- |
| `--image` | The image to use. Required. |
| `--run` | The file of the [run](runs.md). `record` and `import` write it, `find` and `cause` read it. Required, but not for `cause`. `shake` does not have it. |
| `--vm` | The virtual machine for the image. By default, the one that runs `Tools.image`. Give it when the two images have different versions of Pharo. |
| `--limit` | The time in seconds that one replay may take, at least 1. It also holds for the copy that lists the tests of the packages: when the list is not complete in time, the command ends with an error. |
| `--folder` | The folder in which TestOrder makes its own folder for the copies. By default, the folder for temporary files. |

## `record`

Runs the tests of packages in a copy of the image, and writes the run.

```sh
pharo Tools.image testorder record --image My.image --packages 'My-Tests,Other-.*' --run all.run
```

| Option | Meaning |
| --- | --- |
| `--packages` | Names of packages with commas between them. A name can be a regular expression, as for the command `test` of Pharo. Required. |
| `--seed` | The seed to give to the runner of the image. |
| `--deprecations-as-errors` | Treat deprecations as errors, as the CI of Pharo does. Pharo 13 has no such option and ignores it. |

## `import`

Reads the order from what a CI build of Pharo left. It runs no test.

```sh
pharo Tools.image testorder import --image My.image --console console.txt --reports reports --run build.run
```

| Option | Meaning |
| --- | --- |
| `--console` | The file with the console of the build. |
| `--reports` | The folder with the JUnit reports of the build. |

At least one of them is required. [Runs](runs.md) says what each of them holds.
The command prints the packages and tests that the image does not have, and the
packages of the console that have no report.

## `find`

Searches which earlier tests make the victim fail, and writes the report.

```sh
pharo Tools.image testorder find --image My.image --run all.run \
	--victim 'FooTest>>#testBar' --workers 4 --report report.md --snippet snippet.st
```

| Option | Meaning |
| --- | --- |
| `--victim` | The test that fails, with the name that the reports print. Without this option, the run must have exactly one failure. |
| `--workers` | How many images may run at once, at least 1. |
| `--repeat` | How many times a list is replayed to know that its result is stable, at least 1. |
| `--hiders` | How many tests that hide the failure to look for, in each of the two places. 0 leaves this step out. This step replays the list with each suite of the run, so it can be the longest one for a run with many packages. |
| `--report` | The file for the report. By default, the report goes to the console. |
| `--snippet` | The file for the code that reproduces the failure. |

Run the snippet in a copy of the image, because it changes what the tests
change:

```sh
pharo Copy.image st snippet.st --quit
```

In Pharo 13, the image takes every command line that names a file ending in
`.st` for its own command `st`. So give the snippet another name there, such as
`--snippet snippet.txt`, and rename the file before you run it.

## `cause`

Searches what around a test makes it fail only sometimes, and writes the report.
[What makes a test fail only sometimes](causes.md) lists what is changed.

```sh
pharo Tools.image testorder cause --image My.image --test 'FooTest>>#testBar' \
	--workers 2 --report cause.md --snippet cause.st
```

| Option | Meaning |
| --- | --- |
| `--test` | The test to explain. Required. A test with parameters has the name that the reports print, such as `'FooTest>>#testBar(#size->3)'`. The `#` signs may be left out, but a test with exactly this name comes first. When two tests of a class have the same name, the first one is taken; with `--run`, the one that failed. |
| `--run` | A run in which this test failed. The tests that came before it then run before it each time, and a cause that gives another failure than the one of the run is named after the others. By default, the test runs alone. |
| `--workers` | How many images may run at once, at least 1. More of them than the computer can serve make each one slow, and a slow computer is one of the causes. |
| `--repeat` | How many times a run is repeated to be sure of a cause. |
| `--report` | The file for the report. By default, the report goes to the console. |
| `--snippet` | The file for the code that makes the test fail each time in a stock image. |

The snippet needs only SUnit and the test. Run it in a copy of the image, as the
one of `find`. When the test also needs earlier tests, the snippet has them too.

## `shake`

Takes packages whose tests pass, and lists the tests that fail when one thing
around them changes. A project can run it once a week in its CI.

```sh
pharo Tools.image testorder shake --image My.image --packages 'My-.*' \
	--workers 2 --report shake.md --details causes
```

| Option | Meaning |
| --- | --- |
| `--packages` | Names of packages with commas between them, as for `record`. Required. |
| `--without` | What not to change, with commas between the words. `testorder shake --help` prints the words. |
| `--workers` | How many images may run at once, at least 1. |
| `--repeat` | How many times a run is repeated to be sure of a cause. |
| `--report` | The file for the report. By default, the report goes to the console. |
| `--details` | A folder for the reports, as `cause` writes them, each with its code for a stock image. A file has the name of its test, with the parameters, and a number when two tests would have the same file. Tests that share a cause, such as a port, have one report together. |

A test that fails without a change is named apart, and nothing is changed around
it. Use `cause` for it.
