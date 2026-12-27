# Real cases of tests that fail only sometimes

What TestOrder says about flaky tests of [Pharo](https://github.com/pharo-project/pharo)
that somebody had already repaired. The repair tells the true cause, and TestOrder
did not know it: it got an image from before the repair and the name of the test.
All of it was measured on 24 and 25 December 2026, on Windows 11 x86-64.

## Ten cases

| Case | Test | What the repair says | What TestOrder says |
| --- | --- | --- | --- |
| [20422](https://github.com/pharo-project/pharo/pull/20422) | `FLEphemeronTest>>#testWeakKeyAssociationMourningBeforeMaterialization` | The garbage collector ran before the test looked | The garbage collector, once, in `FLEncoder>>#initialize` |
| [20720](https://github.com/pharo-project/pharo/pull/20720) | `ByteSymbolTest>>#testNewFrom` | The garbage collector removes unused symbols between two counts | The garbage collector, once, between two sends of `Symbol allSymbols` |
| [20437](https://github.com/pharo-project/pharo/pull/20437) | `ZipArchiveTest>>#testArchiveWithThousandFilesShouldWork` | Two images use the same folder | Another program deletes `testfiles` in the folder for temporary files |
| [20499](https://github.com/pharo-project/pharo/pull/20499) | `TCPSocketTest>>#testDataReceive` | Two images use the same port | Another program listens to the port 42324 |
| [20482](https://github.com/pharo-project/pharo/pull/20482) | `DiskFileAttributesTest>>#testModificationTime` | The time of a file can be a little behind the clock, and then the second before | The clock of the files, when a second ends; and midnight |
| [20642](https://github.com/pharo-project/pharo/pull/20642) | `ZnStaticFileServerDelegateTest>>#testBasicGetWide` | A second ends between the file and the answer | The end of a second, before a step in `setUp` |
| [20478](https://github.com/pharo-project/pharo/pull/20478) | `ZnClientTest>>#testGetGeoIP` | It asks a server on the internet | The network |
| [20492](https://github.com/pharo-project/pharo/pull/20492) | `ZnEasyGraphicsTest>>#testGetGif` | It asks a server on the internet | The network |
| [20766](https://github.com/pharo-project/pharo/pull/20766) | `ZnUrlContentsTest>>#testRetrieveContents` | It asks a server on the internet | The network |
| [20778](https://github.com/pharo-project/pharo/pull/20778) | `ProcessSpecificTest>>#testDynamicVariable` | A time limit of 2 seconds is too short for a slow computer | The speed of the computer: the image stands still for 2.5 seconds |

The code that TestOrder wrote was then run in images without TestOrder, each time
in a fresh copy: 20 times in the image from before the repair, and 20 times in the one
with it. It failed 20 of 20 times before, and passed 20 of 20 times after, in all ten
cases.

| Case | Before | After | Time of the search |
| --- | --- | --- | --- |
| 20422 | Pharo 15, build 216 | build 217 | 136 s |
| 20720 | Pharo 15, build 331 | build 332 | 97 s |
| 20437 | Pharo 15, build 229 | build 230 | 217 s |
| 20499 | Pharo 15, build 255 | build 256 | 161 s |
| 20482 | Pharo 15, build 247 | build 248 | 111 s |
| 20642 | Pharo 14, build 826 | build 828 | 309 s |
| 20478 | Pharo 14, build 806 | build 807 | 178 s |
| 20492 | Pharo 15, build 252 | build 253 | 155 s |
| 20766 | Pharo 15, build 331 | build 346 | 212 s |
| 20778 | Pharo 15, build 346 | build 346 and the change of the pull request | 90 s |

The builds are those of <https://files.pharo.org/image/>. Two images ran at a time. Two
cases need a word more:

- **20478.** The repair removed the test and wrote another one, `testContentReader`, for the
  same code of Zinc. The code for the image with the repair runs this one.
- **20778.** This pull request was still open, so its methods were compiled in a copy of
  the image.

The answer for 20482 has a second cause, midnight. It is true as well: the test puts
the date of one look at the clock and the time of another look together. When
midnight falls between the two, the result is a day too early. The same step in the
middle of a day does not make the test fail. The search names each cause that it could
confirm.

## Cases that were not built

- [20462](https://github.com/pharo-project/pharo/pull/20462), a test of processes. It failed
  when the computer stood still for so long that the time limit of SUnit, 10 seconds, was
  over. Each test fails then, so it says nothing about this one.
- [20028](https://github.com/pharo-project/pharo/pull/20028), `DebugPointObserverTest`. The test
  looks for a node of the tree of a method in an identity set, and Pharo sometimes makes the
  tree again. None of the changes makes it do so, and the answer was "No cause
  was found".
- [19095](https://github.com/pharo-project/pharo/pull/19095), a test of Monticello about the
  digits of a time stamp. The stamp was written when the image was built, not while
  the test ran, so no change around the test reaches it.

## Whole packages

`shake` also ran on packages whose tests pass: 3,066 tests of Pharo 14, build 828, and
2,020 tests of six public projects in the same build. One copy of the image ran at a
time.

| Tests of | Tests | Named | Copies | Time |
| --- | --- | --- | --- | --- |
| Pharo: `System-Time-Tests` | 668 | 21 | 650 | 22 min |
| Pharo: Network, Zinc and Zodiac | 397 | 19 | 126 | 23 min |
| Pharo: random numbers, sessions, environment variables, finalization, caches, jobs, Epicea, Ombu, `Files` | 378 | 7 | 547 | 32 min |
| Pharo: the file system, Monticello and TaskIt | 566 | 30 | 493 | 27 min |
| Pharo: Fuel and STON | 1,057 | 0 | 616 | 69 min |
| [ZTimestamp](https://github.com/svenvc/ztimestamp) `f19566c` | 80 | 2 | 156 | 12 min |
| [Teapot](https://github.com/zeroflag/Teapot) `e0e125d` | 79 | 65 | 226 | 46 min |
| [Voyage](https://github.com/pharo-nosql/voyage) `cfc2118` | 29 | 0 | 7 | 1 min |
| [DataFrame](https://github.com/PolyMathOrg/DataFrame) `7760166` | 672 | 0 | 34 | 7 min |
| [PolyMath](https://github.com/PolyMathOrg/PolyMath) `181bdf14` | 348 | 1 | 41 | 6 min |
| [Seaside](https://github.com/SeasideSt/Seaside) `dbf0d28a` | 812 | 0 | 50 | 10 min |

The time depends on what the tests ask for, and less on their number: a test that
never asks for the clock, a file or the network needs no copy of its own.
With two copies at a time, the 80 tests of ZTimestamp took 7 minutes and a half in place
of 12, with the same answers. For one test, `cause` took between one and five minutes, as
in the table of the ten cases.

Each of the 145 named tests was then judged by hand, from its code and the place that the
report gives:

| What is wrong | Tests | Which ones |
| --- | --- | --- |
| The test | 139 | 65 use the port 1701, and 5 of them also a file name that is always the same. 21 ask for a server on the internet or for a name on the network. 30 have a time limit or a wait that a slow computer does not keep. 15 read the date twice. 6 share a folder whose name is always the same. 1 needs certain digits of the clock, and 1 a lucky random number. |
| The code that it tests | 1 | `TTLCacheTest>>#testExpiring`. `TTLCache` counts whole seconds, so an entry can go away up to one second too early. |
| TestOrder | 5 | Tests that set an environment variable themselves. |

The five false answers, 3 in 100, came from one fault. TestOrder hid a variable, and the
variable stayed hidden after the test had set it. Now the variable is taken away
for real, so the test can set it. The same tests ran again after this repair, and
none was named.

The first runs also named some sound tests whose failure was the work of the change itself:
many runs of the garbage collector brought them to their time limit, or they
measured a duration while the clock made a step. This is why these changes have a control
now. The numbers above are from after that.

A test in the table is not a test that fails often. Most of them fail only on a bad
day: at midnight, on a computer without a network, or beside another run. The report
says which day that is.
