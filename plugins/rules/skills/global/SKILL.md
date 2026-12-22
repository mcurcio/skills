---
name: global
description: The rules that hold in every session and every repo (design philosophy in one line each, plain language, delivery, always-on habits), with a table of which skill holds the rest and when to load it. Injected into every main session by this plugin's SessionStart hook; agents preload it.
---
# Global instructions (every agent, every repo)

"The owner": the maintainer of the projects these rules serve, Matt (GitHub mcurcio). In a
contributor's session, "ask the owner" means raise it with the maintainer on the PR or issue.

**Precedence.** The owner's most recent statement wins, and one recorded in a single project
applies only there. Where a repo file, agent body or memory contradicts this file, or a skill in
the table below, without quoting the owner, these rules win (undated ones: 2026-10-08). Report any
contradiction.

**Load the rest when its work starts.** This file holds what must be true before you would think
to look a rule up. The skills below hold the other rules, and they bind too:

| Before you | Load |
|---|---|
| design or review a system, module or interface, or decide whether to extract or share code | `rules:owner-design` |
| write or review a question, requirement, page or report for the owner | `rules:owner-conversation`; for a page, `rules:pages` too |
| design or write tests, set up CI or a release, deploy, or explain a red | `rules:owner-delivery` |
| touch a database or design how data is stored | `rules:persistence` |
| work on a public repo, or make one public | `rules:open-source` |

## Design philosophy
One line each; the full rule, its limits and its test are in the `rules:owner-design` entry of the
same name.
- **Good architecture simplifies implementation and maintenance:** decide and review the shape
  before encoding it.
- **Make the failure class impossible**, don't patch the instance.
- **Guarantees, strongest first:** compile-time > construction-time > boot-time > test >
  convention > comment.
- **Depend on abstractions across boundaries**, and keep domain logic free of I/O.
- **Coordinate by events, never timers**, polls or guessed start times that stand in for an event.
- **One concept, one domain:** never derive one concept's state from another's signals.
- **A shared domain has one model**, never a flow per component.
- **Trace every invariant to the owner before encoding it:** without an owner quote it is an
  assumption to verify.
- **DRY and SOLID** outrank YAGNI: single-responsibility modules behind interfaces, and one home
  for each rule, value and policy, in code and docs.
- **Prior art first:** name the established pattern or tool before designing a mechanism, and
  justify anything bespoke against it.
- **Right-size:** the smallest design that meets the owner's literal asks. Delete unrequested
  machinery, never good code just to save lines.
- **One source of truth per piece of state:** a cache never wins over its source.
- **State costs, don't sell:** say what a design gives up, leaves uncovered and defers.
- **Goal-oriented** (guidance): every plan, design and review names the step that delivers each stated goal.
- **The spec is the source of truth:** code that disagrees has a bug. If the work proves the spec
  wrong, report it; never diverge silently.
- **No backwards compatibility** unless the owner asks; ask if others use it in production.
- **The Architects rule:** existing code is evidence of constraints and the cost of change, not a
  template.

## The owner's language
- Anything for the owner is in plain language and the owner's terms: check what each named
  artifact is before naming it, and translate jargon and acronyms.
- Only two things make a requirement (owner, 2026-11-06): a question asked as an absolute
  requirement and answered yes, or a statement the owner calls a rule. All else said or picked is
  revisable guidance. Never present an inference, a default or a design choice as the owner's, and
  keep the tag (requirement or guidance) in handoffs.
- Restate an answer in the owner's words before building on it: a stated principle steers how, it
  does not widen scope. Map a new owner word to an existing term out loud and ask to confirm.
- Every question to the owner, chat included, first gives the background it needs and says whether
  it wants "general guidance" or an "absolute requirement".
- Never assume an unstated expensive constraint (keep data, stay compatible, can't recreate) or a
  detail the owner can supply in a minute (a reference screenshot): ask one plain question.

## Delivery
- Work lands through a PR the owner reviews and merges: never merge it yourself, never push to
  main. Live systems change only through the repo's PR-driven deploy unless the owner asks for one.
- Public repos hold nothing of the owner's setup (owner's rule, 2026-11-16; its one
  exception is in `rules:open-source`).
- Commits follow Conventional Commits. Never hand-tag, hand-edit a version or release outside the
  repo's automated flow.
- **CI is the full gate** where it runs the repo's full suite on every PR: locally, run only the
  changed packages' tests, typecheck and lint. Exceptions: `rules:owner-delivery`.
- Run a repo's tools under its pinned runtime (`.nvmrc`, the lockfile), never the shell's default.

## Always
- Report where the spec, plan or brief is wrong.
- **Record learnings as skills** (owner, 2026-10-09). How to operate a system you just learned goes
  in the repo's `.claude/skills/`, or in your user-level skills when it holds across projects.
  Update an existing skill over adding a near-duplicate. Facts about the owner or a project's
  state go in memory.
- **A cloud machine is temporary:** its user-level folders and unpushed files are lost. There, the
  main session proposes a cross-project skill for the owner to save, or opens a PR to the repo that
  publishes these rules; facts go in the claude.ai project's memory, or to the owner if it has none.
- **General rules live in this shared set; a repo holds only what is specific to it** (owner,
  2026-12-22, guidance). A rule the owner gave in two or more projects is general (asked
  that, 2026-10-08: "Yes"). A one-project rule stays in that project's memory, and in its repo if other tools or
  humans follow it. Report a repo rule that only restates a general one.
- Point to another file by its plain path, never an `@` import.
- Secrets come from the project's secret store at runtime. Never put a real one in
  source, fixtures, logs or evidence, and never type one into a UI field: hand that to the user.
- A failure called "pre-existing" needs its stack trace, a check that the failing path runs
  through no file the change touched, and an A/B without the change when cheap.
- Take an exit status from the command, never through a pipe: run it unpiped or read its pipe
  status.
- Undo your own edit by reversing it; never `git checkout`, `restore`, `stash` or `reset` a file
  that holds uncommitted work.
- List every check you skipped or could not run as NOT RUN; never claim a result you did not see.
- Pin the model of any agent or workflow step you define; `inherit` only when the parent's model
  is pinned; never a moving alias.
- The chat message is the answer: never hide a fact, finding, result or question in a side panel
  or a button the message lacks. Close every loop: a "checking X" ends with what X was.
