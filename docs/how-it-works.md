# How it works

TestOrder replays a run again and again, each time with fewer tests, and looks
only at one test: the victim. Then it compares the image with and without the
test that causes the failure.

## A replay

`TOReplayer` runs a list of tests, in the given order, in a fresh copy of the
image and of its changes file. Each copy is in a folder of its own, with its own
home folder and its own folder for temporary files. The copy is deleted when the
replay ends. When a replay takes longer than the time limit, it is stopped.

A small script outside of Pharo makes the copy, starts it and stops it at the
limit: a shell script on macOS and Linux (`TOUnixImageCopy`), and a PowerShell
script on Windows (`TOWindowsImageCopy`). On Windows, a copy stops the servers of
Zinc that the image had when it was saved: Windows lets two programs listen to one
port, so the copy would take calls that are meant for your image.

Nothing is loaded in the copy. Loading code compiles methods, announces changes
and fills caches, and any of these can hide the failure. The copy runs one piece
of code, which `TOScriptWriter` makes from the methods of `TOImageScript`. So
TestOrder can explain a failure in a stock image.

The tests run as the command line of Pharo runs them: one after the other, with
the resources of a suite shared by its tests and reset at its end. Tests that
come after the victim are left out from the start.

`workers:` says how many copies may run at the same time. The answers do not
depend on it.

## The verdict

A replay gives one of four verdicts, and it is always about the victim:

| Verdict | Meaning |
| --- | --- |
| passes | The victim passed. A skipped test counts as passed. |
| fails in the same way | The exception has the same class, and the same statement of the test failed. |
| fails in another way | The victim failed, but not like that. |
| broke | The image crashed, the time was over, or the victim is not in the image. |

Only the second one counts as a reproduction. The text of the exception is not
compared, because it often holds a time, a hash or a path. When a method has the
same statement more than once, the place of the statement in the method counts
too.

During the search, TestOrder observes nothing but the results of the tests.

## The steps

`TOInvestigation` does these steps. Its `status` says how they ended.

### 1. Is there something to find?

The whole list and the victim alone are both replayed several times
(`repeats:`, at least once).

- The whole list never makes the victim fail, or always in another way than the
  run says: `#notReproduced`. Something else than the order decides, such as
  another version of the code or the machine.
- The victim alone fails in the same way: `#failsAlone`. No earlier test is
  needed.
- The same list gives different results: `#unstable`. Time or processes decide.
  This search stops, and the report shows the command for
  [the other search](#what-is-around-a-test).
- The runs do not come to the end of the victim: `#broken`.

The search starts only when the whole list always fails in the same way, and the
victim alone never does. Most often it then passes. It can also fail in another
way each time. This does not end the search, because an earlier test can repair
that other failure. The next steps show whether the victim ever passes.

### 2. Reduce

TestOrder leaves out suites, then classes, then tests, as long as the victim
still fails in the same way. `TOReducer` is the *ddmin* algorithm of Zeller and
Hildebrandt. It gives several candidates at once, and they are replayed at the
same time. An order that was already replayed is not replayed again.

Two libraries for Pharo reduce inputs:
[Shin](https://github.com/FedeLoch/Shin) and
[ddmin](https://github.com/Alamvic/ddmin). TestOrder uses neither of them. Both
ask about one candidate at a time, so they cannot use several images. `ddmin`
only tries to leave parts out, and never tries to keep one part alone, which is
the fast way when one test in thousands is the culprit. Shin brings a framework
for grammars, which a list of tests does not need. The algorithm itself is one
small class.

### 3. Confirm

The final list is replayed several times, and so is the list without each of its
tests in turn.

- The list always fails in the same way, and the victim always passes when any
  one test is left out: `#found`.
- The list always fails in the same way, but without one of the tests the victim
  always fails in another way, or the run always breaks: `#notConfirmed`. Such a
  run does not show that the test is needed. A victim that alone fails in another
  way often ends here.
- The same list gives different results: `#unstable`.

Some lists run in more than one step. The list without a test, for example, can
be one that the search already tried. When such a list gave another result in any
step, all its runs count, not only the ones of this step.

The report has the counts in each case. Only `#found` goes on to the next steps.

This shows that no single test can be left out. It does not show that the list
is the shortest one possible: another list, with other tests, can be shorter. If
several tests can cause the failure, the answer has one of them, and which one
depends on the order.

### 4. Tests that hide the failure

Some tests repair what the culprit broke. When they run between the culprit and
the victim, or before both, the victim passes. TestOrder takes the suites of the
run one by one, also those that run after the victim, and adds the tests of the
suite to the list, once before it and once right before the victim. When the
victim then passes, it reduces the added tests to the ones that are needed for
this. The list with these tests is replayed several times, as in the other steps.
When the victim passes each time, they hide the failure, and the report names
them. When it does not, the report names them apart, with the counts: nothing
shows then that they hide anything. All the runs of the same list count here too,
also those of the whole list in the first step. When the whole list gave different
results in a later step, the report says that it is not stable.

The tests of a suite are added together first. So a test whose effect is taken
back by another one of its suite is not found. Each suite is tried once, so a
test that hides the failure only now and then can be missed. When the run breaks with the
tests of a suite, or the victim fails in another way, these tests cannot be
judged, and the report names the suite. `hiderLimit:` says how many to look for
in each of the two places.

### 5. Explain

This step uses separate replays. For each culprit, TestOrder writes down the
state of the image right before the victim, with the culprit and without it:

- methods: source, time stamp and protocol;
- classes: their definitions;
- class variables, and the variables of the class side;
- globals;
- packages;
- subscriptions to the announcements of the system.

For a variable and for a global, the state has two things: the value as a text,
down to some depth, and one number for all that the value holds. So TestOrder
also sees a change that is far inside a value, such as an element of a large
collection. It cannot show this change, and then the report says only that
something in the value changed. The number of an object counts its class and the
numbers of all that it holds, and their order when it has one. So TestOrder also
sees that two elements changed places, or that a symbol became a string with the
same letters. The number has limits too:

- It counts the objects that are nearest to the variable first, and stops before
  the step that would make more than 50000 objects. A change further away is not
  seen.
- Two objects of one class that hold the same have the same number. When only
  these change places, or when a copy comes in the place of the original, nothing
  is seen.
- A class and a method count by their names. Nothing is seen when a variable holds
  another method with the same name. A changed method of a class is seen apart from
  the variables.
- Objects at the same distance from the variable can hold each other. The number
  follows at most seven such steps, one after the other.
- It does not look inside a process, a semaphore, a block, a weak array, a
  package or an object that belongs to the virtual machine. These hold the state
  of the run.

The state is written only there, and never before the culprit. Reading can hide
a failure: a method definition of Monticello keeps the time stamp that it read
once, so an early reader repairs the case of [this page](real-case.md).

Some things differ in every replay, such as a clock or a cache. TestOrder writes
the state without the culprit twice, and leaves out what differs between these
two.

Then it looks for the difference that decides. A replay keeps a part of the
image right before the culprit, such as the compiled method, and puts it back
right before the victim. If the victim passes, this part decides. TestOrder
starts with all the differences and reduces them in the same way as the tests.
It first takes the differences that it can show. Only when these do not decide,
it adds the ones that are far inside a value.

It can undo a method, a variable, a global, a subscription and a class that was
added. Each subscription is undone apart from the others. A variable is put back
together with what its value holds: when a test adds an element to a collection,
the element is taken out again. TestOrder cannot undo a changed definition of a
class, a removed class or a package without compiling, which would change more.
When no difference that can
be undone decides, the report says so. The reason can also be an object that no
variable holds, a file, or a change beyond the limits above.

## The report and the snippet

`TOReport` writes all this in Markdown, with the counts of the replays.

`TOSnippet` writes code that runs the final list in an image without TestOrder.
The last test is not protected, so its failure opens a debugger, or ends the
command line with an error. The snippet is itself run in a fresh copy of the
image, which reads it as the command `st` of Pharo does. This command ends a piece
of code at each exclamation mark, also inside a comment, so the snippet writes
`%21` for the ones in the name of a suite or a test. The snippet does what a
replay does: the resources of a suite are ready before its first test, an earlier
test can fail or be skipped, and two instances of a test stay two instances. When
the class of the victim expects it to fail, the failure is that it passes, and
the snippet signals a failure then. TestOrder compares the failure as in the replays, with the
statement that failed, and the report says whether the victim failed in the same
way. When it did not, the command `find` does not write the snippet.

## What is around a test

`TOCauseSearch` looks for the reason of a test that fails only sometimes. It
replays the test as above, but the tests that run do not change. One thing
around them does. [What makes a test fail only sometimes](causes.md) lists
these things.

### 1. Watch

The first replay changes nothing, and writes down what the test asks for: the
clock, a wait, the names of files, folders, environment variables, names of
computers, ports, random numbers, identity hashes. Each time is a *step*. It has a
number and its place: the methods from the test down to the call, with the
statement of each. A second replay tells which names of files are the same each
time. Another one finds the methods that the test runs, for the garbage collector.

What the test does not ask for is not changed. What SUnit and the replay ask for
themselves is no step.

### 2. Without a change

The test is replayed several times (`repeats:`). When it always fails, the search
looks for a change that makes it pass.

### 3. Try

The test is replayed once with each change, one kind after the other. A change
that acts at one step is tried at the steps with different places, and at some
steps of each loop. A change that does not decide leaves the test as it was.

A change at many steps can stop the image, for example when the garbage collector
runs while an object is only half made. The test then does not end. So the search
tries each half of these steps, and halves of the halves, until the test ends in
another way or one step is left. The report names this step.

### 4. Make it small

When the test ends in another way, the change is made as small as possible. For
the garbage collector, for the network and for the others that act at more than
one step, the search leaves out steps as long as the test still ends in this way,
with the same `TOReducer` as above. So the answer is one run of the garbage
collector at one place, and not one at each step.

A test can make more steps with a change than without it: a client without a network
tries again. When all the steps that the first replay saw are not enough, the change
stays at each step.

### 5. Confirm

- The test is replayed several times with the change. It must end in the same
  way each time.
- It is replayed with the control of the change, when it has one. It must
  *not* end in this way, or not each time when the test also fails now and then
  without a change.
- For the digits of the clock, the control is also replayed before step 4, with all
  the looks at the clock. When only some of the looks change, a test that measures a
  time compares two clocks, and how it ends is chance.
- When the test fails now and then without a change too, this can still be by
  chance: a test that fails 9 of 10 times often fails ten times in a row. So the
  test is replayed more, as many times with the change as without it. Where the
  change has a control, the control takes the place of "without it". With the
  change, the test must never end in another way. On the other side, it must do so
  ten times. A change that does nothing gets this result once in a thousand
  times. For a test that fails half of the time this takes about 20 runs more, and
  for one that fails 9 of 10 times about 200. After 300 runs of each side the search
  gives up, and the report says so.
- The snippet for a stock image is run several times too. The report says how often
  the test ended in this way with it.
- When the test always fails without a change, and one change makes it pass, the
  search also looks for a change of the same kind that makes it fail each time.

The `status` is `#found` when a change passes all this, else `#notFound`. The
report then lists what was tried. `#broken` means that the runs do not come to
the end of the test.

### Where the change acts

The report shows the place of the step: the statement of the test, and the calls
from there down to the innermost one. When a resource of the test makes the step,
before the test runs, the place starts in the code of the resource.

### Many tests

`TOShake` does this for whole packages, in a shorter way. Each test is watched
once and then runs under a few changes of each thing that it asks for. Here many
tests run one after the other in the same copy, each under its own change. For
the garbage collector, the tests of a class run together. Only a test that
failed once then runs alone, in fresh copies, through the steps 2, 4 and 5. When
none of these changes decides, all kinds are tried for that test, as in step 3. A test
that uses a fixed port, or a file at a place that all copies share, runs in one
copy at a time.

Many tests can share one cause, such as the port of a server that a whole class
starts. So only the first test that fails under a change gets the whole search. When other
tests of its class fail under the same change, they run alone a few times, with this
change and with its control, or without a change when it has none, and the report names them next to the first one. For
a port, the network and an environment variable, tests of other classes count too. A test that does not fail each time then gets a search of its own.
`TOShake>>#searchesEach:` gives each test its own search.

So `shake` is fast, and can miss a cause that `cause` finds.
