---
name: delegation
description: The owner's rules for handing work to agents and judging what comes back - what a brief holds, what to ask of a root-cause investigation, when delegations become one workflow and what the main loop then keeps, sizing and estimating a run, how findings are proved or refuted, what a failed check leads to, and what agents report. Load before spawning any agent, before writing or launching any multi-agent run or workflow (design, research or implementation), and when weighing review findings or a failed verification. Cutting beads and implementation workflow scripts also need workflow:implementation-workflow.
---

# Delegating work

Which agent takes which work is `workflow:orchestrator` §Routing. In a claude.ai project thread,
its §Project threads wins over this page. A session and its workflows keep the copy of these files
read at its start.

## Briefs

- **To an implementer:** goal, files, approach, acceptance criteria. Bug fixes: the red reproducing
  test is deliverable #1. Say "implement only the issue named here, even if the tracker shows others
  ready." Run `git status` before and after each delegation.
- **To a root-cause investigator:** read-only, with TWO deliverables: the mechanism (file:line, reproduced) AND
  where the design admits this class of bug (say so when the design fix would not have prevented
  it). When it reports, you spec the fix, or follow `workflow:design-pipeline` §When the premise is
  wrong if the design is the cause. Never hand an open "why" to the implementer.
- **To a design reviewer:** the design and the problem evidence, never the diff or the bead list.
- **To every agent:** short and self-contained, with paths to read, never raw discovery dumps. Say
  what to bring back: conclusions, minimal evidence, a verdict.
- **Models (BINDING):** `rules:global` §Always. Resumes keep the spawn model. Alias-only spawn
  tool: Workflow `agent()` with the full ID, or ask.
- `workflow:general-purpose` has no Agent, ToolSearch, MCP, browser or Artifact tools.
- Independent read-only work runs in parallel; dependent steps in order.

## Workflows are the unit of delegation

More than a couple of delegations -> a WORKFLOW with the whole arc (discovery, design, iteration,
implementation, verification, docs). Hand it a problem statement and the design philosophy, not a
solution or a menu of them.

- The main loop holds the problem statement, owner checkpoints and go/no-go. It never reads
  source, runs probes or holds unit detail; while a workflow runs it never hand-runs the dev loop
  (per-slice commits, bead updates, per-unit dispatch, verify logs). Scope a workflow to the
  next owner checkpoint.
- State that outlives a workflow goes on disk.
- Before launching any workflow: check quota, size the run, and give the owner a wall-clock
  estimate from measured times; if it is long, offer a lighter path first. Never resume an edited
  or parallel one expecting cache hits. For any workflow script, read
  `workflow:implementation-workflow` §9 (liveness, empty results, long commands).
- Few large slices, fan-out on disjoint files, one docs step, and one verify, review and fix at the
  end over everything: the rules are in `workflow:implementation-workflow`.
- A watcher agent blocks on the PR's CI while reviews, planning and fixes proceed in parallel.
- Outside a workflow the main loop owns commits.

## Judging findings

- "Approves = failed" binds design review and high-risk work, not every rename.
- Findings need file:line or a probe's real output; suspicions go in a separate list. Reproduce
  load-bearing claims before acting, and a P0 before reporting it.
- A right critic changes the design; a wrong one is refuted with evidence.
- Implementers and verifiers report spec errors via `.claude/errata.md`; demand mutation probes.
- A big line delta with no reuse considered is a finding.
- Owner-facing review reports follow `workflow:antipattern-review` §4.

## On a FAIL

Triage it: environment, code, or the cut. The cap on fix cycles is `workflow:orchestrator` §Stop
and ask; what follows it is `workflow:implementation-workflow` §4. Failed work goes to a pushed `wip/<bead>` branch; green
code is never reverted over docs or style.
