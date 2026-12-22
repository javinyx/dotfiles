---
name: debug
description: Root-cause loop for bugs, failing tests and performance regressions. Use when something is broken, throwing, failing, flaky or slow, or the user says "debug" or "diagnose".
---

1. **Build a loop that goes red.** Before reading code for a theory, get one command that reproduces the user's exact symptom: a failing test, a curl, a CLI run against a fixture, a browser script, a replayed payload, or a `git bisect run` harness. Make it fast and deterministic; for a flaky bug, loop it or add load until it fails often. Run it and show the output. If no loop is possible, stop, say what you tried, and ask for access, a captured artifact or permission to instrument.
2. **Minimise.** Cut inputs, steps and config one at a time while it stays red, until every remaining piece matters.
3. **Hypothesise.** List two to four ranked causes, each with a prediction that would prove it wrong. Show the list to the user, who may already know which it is, and carry on without waiting.
4. **Probe.** Test one prediction at a time with a debugger or targeted logs tagged `[DEBUG-xxxx]`. For slowness, measure a baseline and profile instead of logging.
5. **Fix the root cause.** Turn the minimised repro into a regression test that exercises the real failing path, watch it fail, fix, watch it pass, then rerun the original loop. If no seam can hold such a test, say so rather than writing a shallow one.
6. **Clean up.** Remove every `[DEBUG-` line and throwaway harness, and state the confirmed cause in the reply or commit message.

Redact secrets in any output you show.
