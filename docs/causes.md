# What makes a test fail only sometimes

A test that passes now and fails later, with the same code, depends on something
around it. `TOCauseSearch` and the commands `cause` and `shake` change one thing
around a test at a time, and look for the one that decides. This page lists what
they change, why these things were chosen, and what each change can disturb.
[How it works](how-it-works.md#what-is-around-a-test) has the steps of the search.

## What is changed

A change is made only when the test asks for the thing, itself or in the code
that it runs. The word in the first column is the one for `--without`.

| Word | What is changed | How it happens in real life | What else it can disturb |
| --- | --- | --- | --- |
| `collector` | The garbage collector runs before a send. | The virtual machine runs it when its memory is full. That can be at any place where the code makes an object. | The test takes longer. When many runs of the collector bring it to its time limit, this is no answer. |
| `second` | The test waits before a step until the clock has just passed to the next second. | The end of a second falls between two looks at the clock. | The test takes up to one second longer. |
| `files` | A second ends right before a step, and a file that is written in the next 10 milliseconds still has the second before. | Linux and Windows take the time of their last tick for a file, and the clock of the image is exact. | The test takes up to one second longer. |
| `file` | A file or a folder with the same name is there already, or goes away between two steps. | Two images run on one computer and share the folder for temporary files. | Nothing. |
| `port` | Another program listens to the port. | Two images run on one computer. | A test that only connects to this port finds a program that never answers. |
| `network` | No name of another computer is found. | The computer has no network, or the server does not answer. | Nothing: an address given as numbers is still reached. |
| `hash` | New objects get other identity hashes, so a set or a dictionary has another order. | The hashes depend on all that ran before. | All the objects that the test makes get other hashes. |
| `digits` | The last digits of the clock are zeros. | The clock says such a value now and then, and on some systems always. | Two looks at the clock can give the same time. |
| `midnight` | A new day begins between two steps. | The test runs at midnight. | The time between two steps is up to one second longer. The times of files that other programs write do not move. |
| `date` | The test runs on another day, or at another time of the day. | It does, one day. | The same. |
| `zone` | The local time zone is another one. | The computer is in another country, or uses UTC. | The same. |
| `folder` | A folder lists its files in another order. | Each file system has its own order. | Nothing. |
| `variable` | An environment variable is not set. | Another computer or another user does not have it. | Code outside of the test that reads the variable in this time does not find it either. A test that sets the variable itself finds what it set. |
| `seed` | A generator of random numbers without a seed gets a fixed one. | The seed comes from the clock. | Nothing. |
| `pause` | A wait takes 0.3 or 2.5 seconds longer. | The computer is busy, or a long run of the garbage collector stops the image. | Each time limit that runs in this time comes to its end. |

A change is made in a copy of the image, while the test runs. It puts an object
in the place of some methods of the system, such as the primitive that reads the
clock. The test and the code that it tests are not changed.

The report says for each cause how it happens in real life. A failure that could
never happen there is no answer. For this, some changes have a *control*: a
change that does the same work, but without the thing that should decide. For
the last day of a year, for example, it is a day in the middle of a month. For
midnight it is the same step to the next second, but in the middle of a day. When
the test fails with the control too, the change itself disturbs the test, and it
is not named as a cause. `shake` lists such a test in a part of its own. Most
of these tests measure how long something takes.

## Why these

The choice starts from flaky tests that somebody repaired in
[Pharo](https://github.com/pharo-project/pharo) since 2019. They were found by the
word "flaky" in the title of issues and pull requests, and then by "random",
"randomly" and "intermittent". An issue, its repair and the backports of the repair count
as one case. These are the causes that the repairs name, as they were on 24 December 2026:

| Cause | Cases | Where |
| --- | --- | --- |
| A slow or busy computer, or a time limit that is too short | 9 | [2951](https://github.com/pharo-project/pharo/issues/2951), [4230](https://github.com/pharo-project/pharo/pull/4230), [5828](https://github.com/pharo-project/pharo/pull/5828), [5938](https://github.com/pharo-project/pharo/issues/5938), [6501](https://github.com/pharo-project/pharo/pull/6501), [9946](https://github.com/pharo-project/pharo/issues/9946) and its last repair [20462](https://github.com/pharo-project/pharo/pull/20462), [11934](https://github.com/pharo-project/pharo/issues/11934), [20761](https://github.com/pharo-project/pharo/pull/20761), [20778](https://github.com/pharo-project/pharo/pull/20778) (open) |
| The order of processes | 6 | [9976](https://github.com/pharo-project/pharo/pull/9976), [20480](https://github.com/pharo-project/pharo/pull/20480), [20484](https://github.com/pharo-project/pharo/pull/20484), [20604](https://github.com/pharo-project/pharo/pull/20604), [20624](https://github.com/pharo-project/pharo/pull/20624), [20773](https://github.com/pharo-project/pharo/pull/20773) (open) |
| Earlier tests | 5 | [14736](https://github.com/pharo-project/pharo/pull/14736), [16584](https://github.com/pharo-project/pharo/pull/16584), [20178](https://github.com/pharo-project/pharo/pull/20178), [20277](https://github.com/pharo-project/pharo/pull/20277), [20669](https://github.com/pharo-project/pharo/issues/20669) (open) |
| A server on the internet | 5 | [6497](https://github.com/pharo-project/pharo/pull/6497), [20371](https://github.com/pharo-project/pharo/pull/20371) (open), [20478](https://github.com/pharo-project/pharo/pull/20478), [20492](https://github.com/pharo-project/pharo/pull/20492), [20766](https://github.com/pharo-project/pharo/pull/20766) |
| The clock | 3 | [19095](https://github.com/pharo-project/pharo/pull/19095), [20482](https://github.com/pharo-project/pharo/pull/20482), [20642](https://github.com/pharo-project/pharo/pull/20642) |
| The garbage collector | 3 | [18591](https://github.com/pharo-project/pharo/pull/18591), [20422](https://github.com/pharo-project/pharo/pull/20422), [20720](https://github.com/pharo-project/pharo/pull/20720) |
| A file or a port that two images share | 2 | [20437](https://github.com/pharo-project/pharo/pull/20437), [20499](https://github.com/pharo-project/pharo/pull/20499) |
| The order or the identity of what is in a set | 2 | [5900](https://github.com/pharo-project/pharo/pull/5900), [20028](https://github.com/pharo-project/pharo/pull/20028) |
| The seed of a generator of random numbers | 1 | [20531](https://github.com/pharo-project/pharo/pull/20531) |
| A crash of the virtual machine | 1 | [6052](https://github.com/pharo-project/pharo/issues/6052) |
| No cause is known, or the test was removed | 3 | [2668](https://github.com/pharo-project/pharo/issues/2668), [2407](https://github.com/pharo-project/pharo/issues/2407), [20672](https://github.com/pharo-project/pharo/issues/20672) |

[Real cases](flaky-cases.md) shows what TestOrder says about ten of them.

For earlier tests there is `testorder find`. For the order of processes there is
[Interleavings](https://github.com/Gabriel-Darbord/pharo-interleavings): when no
change decides, the report shows the command to go on there.

The date, midnight, the time zone, the order of files in a folder and environment
variables come from no case of this list. They are tried because code that asks
for them is common and a change of them costs little.

NonDex and iDFlakies do a similar work for Java, and choose in another way.
[NonDex](https://github.com/TestingResearchIllinois/NonDex) starts from the documentation
of the library of Java. Where it leaves a result open, such as the order of a
hash map or of the files in a folder, NonDex gives another result that the
documentation allows. So each failure shows a wrong assumption. It then looks for
the one call that decides. `hash` and `folder` follow this idea.
[iDFlakies](https://github.com/idflakies/iDFlakies) changes only the order of the tests,
and calls a test that also fails in its first order a flaky one of another kind.
That is where the search for a cause begins here.

## What is not changed

- **The window**: no window, or one of another size. The only case, 2407, was
  removed without a known cause.
- **The language of the system.** No case has it.
- **A clock that jumps back.** No case has it. `date` and `midnight` move the
  clock before the test and forward only.
- **The name and the place of the folder for temporary files.** Each copy of the
  image has a folder of its own with another name, so a test that depends on the
  name already gives different results.
- **Two things at once.** One change is made at a time. A test that fails only
  when the second ends *and* the collector runs is not found.
- **Code that asks the system in another way.** A call to a library of the
  system or a command of the shell reads the real clock and the real network.
