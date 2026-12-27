# Changelog

## Unreleased

- Record a run of tests: the exact order, with classes, parameters, resources,
  suite limits, seeds and results. Read the same from the console and the JUnit
  reports of a CI build of Pharo. A run that is stopped keeps the tests that
  began and the statements that failed.
- Replay an order in fresh copies of an image, several at once, with a time
  limit. The verdict is about the victim.
- Reduce the order by suites, by classes and by tests. Confirm the list, and
  name tests that hide the failure, each checked by repeated replays.
- Explain what the culprit left changed in the image, and check which change
  decides by undoing it alone.
- Write a report and a snippet that reproduces the failure.
- Refuse to write a run, a report or a snippet over a file of another kind, such
  as an image, or under the name of a file that belongs to an image.
- Find what around a test makes it fail only sometimes: change one thing at a time,
  such as the clock, the garbage collector, a file, a port, the network or the
  order of a set, and name the one that decides, with the place where it acts and
  code that shows it.
- Find the tests of whole packages that depend on such a thing, although they pass.
- The command `testorder`, with `record`, `import`, `find`, `cause` and `shake`.
- Pharo 13, 14 and 15, on macOS, Linux and Windows.
