---
name: owner-delivery
description: How the owner wants work tested, landed and shipped, and why. The full rules on CI, tests and releases, and the reasons and incidents behind them - CI as the gate, one review at the end, fan-out on disjoint files, evidence over status, tests that prove behaviour, fast tests, unpiped exit codes, undoing edits safely, honest "pre-existing" and NOT RUN claims, landing by PR, watching PRs, releases from the automated flow, pinned runtimes, run estimates, deploy discipline. Use when writing tests, implementing, verifying, setting up CI or a release, deploying, triaging a red, or deciding what proves a change works.
---

# How the owner wants work shipped

The rules every session needs are in `rules:global` §Delivery and §Always; the rest are below. Your
agent body, and for the main session `workflow:orchestrator` and the delivery rules in
`workflow:implementation-workflow`, add their own. After the rules, this file gives the reasons and
the craft; where a reason seems to differ from a rule, the rule wins.

## CI, tests and releases

- **CI is the full gate** (the rule is in `rules:global` §Delivery; owner, 2026-10-08). Its
  exceptions: run the full gate locally only when CI cannot (spending limit, quota). Mutation probes and tiers the repo says CI skips stay
  local; without such CI, verifiers run every gate the repo lists.
- **Tests prove behaviour** through the real artifact, not its structure; verification checks a
  capability, not a status that can stay green while the capability is dead. Keep tests and each CI
  leg fast: a slow tier is a cost to argue for, not a default.
- **Releases come only from the repo's automated flow after merge**, with no pre-merge release path.
  That flow is semantic-release, never release-please (owner, 2026-11-01, quoted below); Lerna only
  where a monorepo versions packages independently.

## Evidence, not status

- **Capability over status.** In a private project a service reported itself healthy for an
  unknown time while its fallback path was dead; only a drill of that path proved anything. Bind
  assertions to the tool's own vocabulary (the operations its plan reports), not to a log that
  went quiet. In another, the web app broke for every signed-in
  user while every UI test passed, because the browser suite stubbed out the check that failed;
  controller specs passed while the production binary returned 400 to every POST, because the
  specs built a different HTTP pipeline. In a third, `swift test` ran zero assertions and still
  exited 0.
- **Mutation probes** prove a test can fail. A cross-package probe in a private project stayed
  green because the test ran the stale built `dist/` while source maps pointed at `src/`.
- **Pipes.** An implementer reported verify green; the e2e stage had exited 1 with failures, and
  the green was `tee`'s exit code.
- **Undoing edits.** A verifier restored a probed file with `git checkout` and wiped the
  implementer's uncommitted fix; in photo-wall the same move discarded a whole batch, recovered
  only by replaying edits from transcripts.
- **"Pre-existing" and NOT RUN.** An implementer in a private project built a tracker item it
  was never assigned, left 13 failures, and called them pre-existing with a grep that proved
  nothing. In photo-wall a red browser test was re-run as an unrelated flake because the PR had
  not touched that page; the PR had caused it. In another private project a partial check
  followed by a push landed red CI on main. A skipped check stated plainly costs nothing; an
  invented green costs a release.

## Tests the owner values

- photo-wall, after a PR with 6.1k test lines for 3.8k product lines: "I prefer integration tests
  that exercise functional requirements rather than unit tests which exercise internal code".
  Another private project keeps unit tests for library logic and functional checks for what it
  runs. The shared rule is behaviour through the real artifact; the unit-to-integration
  balance is the repo's.
- "All tests should be fast by design": a slow tier is a concession, not a default. The owner rejected a
  10-minute outage step in a CI leg.

## Landing and shipping

- **CI is the gate.** Local full verifies serialized every milestone's check, fix and re-verify
  chain ("there is no reason to do that locally"). In photo-wall one workstream took 6 hours
  ("an insane amount of time"), a third of it verifiers re-running locally, at 27 minutes a pass,
  tiers CI ran in parallel in about 12.
- **By PR, merged by the owner.** "Always PR; never a direct deploy" (a private project):
  the PR keeps a review and audit gate and avoids ad-hoc interactive deploys. PRs can come from a
  separate bot account, so the owner's own account cannot be used by mistake.
- **Watched PRs.** Asked whether to watch a PR, the owner answered "Always": red CI and unread comments
  had sat unnoticed between batches.
- **Releases.** The owner refused to hand-tag a release candidate ("The GHA workflow is supposed to
  handle versioning"). A squash-merge under a non-conventional title released nothing, because
  the commit type drives the version bump. In ear the owner rejected release-please's standing release
  PR (2026-11-01: "I don't like release-please. I prefer semantic release and auto releases
  after PRs are merged. Other repos already follow that precedent"): merging the work is the
  release, with no second PR to merge.
  How: the `releases:semantic-release` skill.
- **Learnings become skills.** The owner, 2026-10-09 (a private project): "I want to start making a
  (global) habit of recording learnings as skills".
- **The implementer lands its own slice.** A separate commit agent costs about 60k tokens of
  context for one `git commit`; one run spent 19% of its tokens on nine of them.
- **Green work is never reverted over paperwork.** A 14-hour run landed 2 of 64 beads, partly
  because verified code was reverted over documentation findings and the loop paid again.
- **Pinned runtime.** Wrong-Node reds look like code: a private project's
  `crypto$2.getRandomValues is not a function` and 29 photo-wall console failures both came from
  a shell defaulting to Node 16.

## Time and cost

- **Estimates and briefs.** A design workflow in a private project ran 24 agents with about 180k
  characters of discovery pasted into every prompt; after 90 minutes it had not reached its gate
  and the owner stopped it: "this is a failed process" (the owner had expected the whole feature built in that
  time). A photo-wall estimate built from the brief's planning figure (85 minutes a bead) said
  6 hours ("6 hours?!? that's crazy"); measured commit times said about 33 minutes a bead.
- **A problem, not a solution.** A workflow handed a pre-decided answer freezes a plan made
  before anything was learned, and every discovery becomes a round trip through the main loop.
- **One review, at the end.** The 6-hour photo-wall workstream (CI is the gate, above) spent
  2 h 15 min in per-lane verify, fix, re-verify and re-review loops; each re-review found a new
  edge (a port, a licence, IPv6) and restarted the loop. The owner's words in photo-wall: "Don't waste
  time verifying each bead in isolation" (2026-09-26); "each adversary and verification must be
  'worth it'. Do larger batches of implementation before paying the overhead of review and
  verification" (2026-10-01). A private project had asked for a verifier and a security review
  at each milestone ("I certainly would prefer to catch issues sooner rather than later",
  2026-10-04); on 2026-10-09 the owner kept the newer answer ("keep the newer rules"). The early signal
  that remains is CI on every push.
- **Fan out.** Serial implementers at 20-30 minutes each, every one re-reading a 1,400-line
  design, made a photo-wall delivery take hours: "There should be an orchestration and fanout
  process where one agent reviews the design and spawns many cheaper/faster subagents to quickly
  build" (2026-09-26); the owner chose the same checkout, with disjoint files and no merge step. Later,
  slices run one after another inside each lane took 2 h 15 min while the lanes themselves ran in
  parallel. In a private project, parallel worktrees inside one package were offered and not
  used (setup cost, merge conflicts, machine load); fan-out on disjoint files in one checkout has
  no merge to pay.

## Deploying

A preview is not an apply, and the deployer reports rather than decides, because a wrong
operation deletes live resources: a change applied in the wrong order can delete what it was
meant to keep. The heads-up before an interactive-auth command
exists so the owner is ready to answer its prompt (a password-manager or biometric unlock,
sudo), which a background agent would leave hanging.
