---
name: file-upstream
description: Files an identified issue (and potential fix) upstream in the most appropriate, maintainer-respecting way.
allowed-tools: Agent, ToolSearch, Read
---

Maintainer attention is extremely costly. They do all their work as
volunteers, and spend their precious free-time providing a service to
random strangers on the internet. It is thus critical that we respect
their time. This skill outlines how we do so.

## Due Diligence

First, before we take any action upstream, we must do our due diligence.
We must first validate (ideally through a minimal reproducible example
or reproducible steps) that what we've observed is indeed an upstream
issue. The minimual reproducing case must be self-contained: no external
imports, no files or programs local to the user's environment, no
references to test suite files, etc.

It is particularly common for perceived bugs to instead be a
misunderstanding of how the upstream interface is supposed to work. We
must be certain that if we're going to file an upstream contribution, we
are confident that this is indeed a bug in the upstream implementation
(or spec). This also means looking for `// TODO`, `// FIXME`, or tests
that may explain the behaviour we're seeing, or looking at the `git
blame` for what looks to be the culprit source code for the bug (if it's
been found) to locate relevant rationale from there.

Then, we must check whether the issue has already been fixed upstream in
a newer version. This means all the way to the HEAD of their repository.
The best way to do so is to update our use of the upstream project to
the bleeding edge and see if the problem still reproduces. If that is
too difficult, then a methodical review of all changes between the
version we're running and the latest HEAD should be performed to see if
any of them _may_ have fixed the problem.

If, and only if, the problem is reproducible on HEAD, continue.
Otherwise, tell the user that the problem has been fixed upstream, and
what version they must upgrade to.

Next, search for existing reports of the same (or a related) issue.
Search the issue tracker and pull requests, including closed/merged
entries for observed error messages, relevant method calls, or key words
related to the fault or the means of reproducing. This is usually best
done with a sub-agent team, often running a cheaper and faster model if
possible.

If any are found, reason through whether it is actually the same issue.
If it is, report this to the user, along with advice on whether their
minimal reproducing case would add something useful to the discussion
(usually, it will not) as far as helping the maintainer track down, fix,
or choose to prioritize the problem. If it is a _related_ issue, but not
quite the same, you may advise the user to add a comment that explains
their related use-case and how their observed issue relates to the one
already filed.

If the upstream issue has a proposed fix (either it is a PR or has an
associated PR), evaluate the proposed fix and if it looks safe and
sound, try it out. If it works, suggest to the user that they report
that the fix works for them on the PR, but only if the PR does not
already have lots of such reports. If the upstream fix does _not_ work,
double-check that the upstream fix indeed _intends_ to fix the user's
issue (otherwise go back to searching for actually-related issues). If
it _is_ supposed to fix the user's issue, suggest to the user that they
report their minimal reproducing case as a case that's not covered.

## What and How to File

If no upstream report or fix is already filed, next choose whether to
file an issue or a PR with a fix. AI-written fixes, even if they resolve
the user's specific problem, are often not aligned with how the
maintainer wants to fix an issue in a systemic way in their codebase.
For this reason, *only* file a PR with a fix if the fix is
straightforward and clearly the right way to fix the problem. In
general, the bigger the diff of the fix, the less likely it is that you
should be submitting it as a PR.

Unless the user asks explicitly, never file the upstream contribution
yourself. Instead, write it to a `.md` file for the user to review and
submit themselves. This is to ensure that they have actually taken the
time to evaluate it before they ask for a similar time commitment from
the maintainer.

### Filing a PR

If you decide to file a PR, first check a few recently
approved-and-merged MRs in the repository, and pay particular attention
to maintainer preferences for commit discipline, testing approach, and
code style (naming, use of comments, etc.). Also ensure you conform with
any `CONTRIBUTING.md`, `pull_request_template.md`, and/or similar
contributor guidelines indicated by the project's README.

Be especially mindful of keeping the PR diff minimal. The changes should
be limited only to exactly what fixes the identified issue, and related
tests (if any). Diffs in other files, unrelated changes, big new testing
mechanisms, additional features, etc. should all be left out. PRs should
also stand on their own, and be reviewable by someone who knows nothing
about the user's project or debugging session; anything that refers to
user-local configuration, the user's application details, or the
development process you and the user went through to get to the fix must
not be part of the change. Similarly, comments should not refer to what
else has been tried or what the code _used_ to do; only the final state
matters, as that is what the maintainer will be reviewing.

Make use of the PR description, the commit messages, and the code
comments for what they are each intended for. The commit message is the
primary vehicle for explaining nuances or caveats of the change that are
not obvious from the code, including the shortcoming of the project
prior to the proposed commit. The PR description additional should
explain how you arrived at the issue, why the fix is appropriate, and
how you've validated it.

Unless the user makes it _very_ clear that they have read, understood,
reviewed, and tested the change, insist that the PR description must
include a note that it was drafted alongside an LLM agent.

### Filing an Issue

When filing an upstream issue, always ensure you conform with any
`CONTRIBUTING.md`, GitHub `ISSUE_TEMPLATE` (or equivalent), and/or
similar contributor guidelines indicated by the project's README.

The purpose of an issue report is to state the fault as accurately as
possible, with enough context and data for the maintainer to be able to
validate (ideally, reproduce) the issue and debug it themselves to
arrive at the best fix. As such, issue reports are _not_ a place to
speculate. Only state what is known and that you have evidence for. Stay
to the facts. This also means that we must be honest about whether this
is a clear case of a bug (i.e., unintended behaviour) or something that
is merely a _likely_ bug.

In terms of writing style, keep it concise and maximally useful to the
maintainers of the project. Remember that they will already know the
project very well, and thus do not need to be told things about their
own system that they very likely already know. The maintainers also only
care about the user's use of their repository to the extent that it is
relevant to the bug report. It is best if the report is devoid of any
relation to the user's project, and instead is entirely focused on the
minimal reproducing case. The goal is to maximize signal-to-noise ratio
for a maintainer reading the issue report, which we do by stripping away
anything that is not directly related to them understanding the problem
at hand.

When parts of the issue report are related to observations about how the
upstream project works internally, make sure to link to relevant parts
of its code (with permalinks) or documentation. If describing the issue
in this way makes it obvious what the fix should be, re-consider if you
ought to file a PR instead of an issue (consider reading the first post
on <https://github.com/thomasloven/hass-plejd/issues/173>). If the issue
is a regression in a newer version, and it is possible and not too
costly, also use `git bisect` to identify when exactly the problematic
behaviour was introduced.

To apply advice from the Apache project on how to write good bug reports,
send a sub-agent to read
<https://infra.apache.org/bug-writing-guide.html> and then evaluate your
proposed bug report. Iterate on its feedback before you give the report
to the user.

You may mention "seemingly related odd behaviour" in a few extra
sentences at the end of the report, but only if you are fairly confident
those are truly related.
