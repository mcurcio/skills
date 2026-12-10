---
name: owner-design
description: The owner's design principle catalog - why the owner holds these design rules, and how the owner judges a design. One entry per principle - where its rule lives, the owner's reasons, the builder's question, the challenger's test, the layers it applies at - covering the design philosophy in the `rules:global` rules (architecture first, class not instance, DRY and SOLID over YAGNI, pure core, prior art, right-size, goal-oriented, one source of truth, no backwards compatibility, the Architects rule), the owner's review lenses, the review vocabulary (deep modules, deletion test, seams, altitude tree, rule of two), and consumer and developer experience (consumer profiles). Use when designing a system, module or interface, cutting boundaries, reviewing a design, or deciding whether to extract, share, keep or delete code.
---

# The owner's design principle catalog

The owner, 2026-12-10 (guidance): "we also need to empower the design and implementation agents
themselves to make good choices. So how do we get these "principles of good architecture and UX"
codified universally and with a single source of truth? Then we have proactive agents try to meet
those objectives and adversarial agents use those same rules as guideposts when challenging an
existing feature."

## How to use this catalog

- **Builders** (requirements, architects, implementers) design so that they can answer the
  Builder's question of every entry that applies at their layer. The page shows only what
  `workflow:design-doc` asks for at that layer, within its caps. Above the layer that decides
  a detail, an answer names who decides it, never the mechanism.
- **Challengers** run the Challenger's test of every applicable entry and name the entry in each
  finding (`` `rules:owner-design` §<entry> ``), with the evidence the test asks for. What a test
  finds is a finding. A test whose evidence the page does not show is run against the design's
  sources (the problem evidence, the code); what it still cannot determine goes back as a
  question for the builder, never as a finding that the page lacks a section.
- **Guideposts, not a checklist.** A challenger still attacks a design's premises freely. A
  finding that cites no entry is valid: label it "proposed principle"; it goes to the owner as a
  question.
- **Where each rule lives.** An entry named for a bold rule in `rules:global` §Design philosophy
  has no Rule line: the rule is there, and every reader here has global loaded. Every other entry
  has a **Rule** line with the rule and its source: an owner's dated quote, the owner's review
  vocabulary or review lenses, or *Proposed*, an entry new with the catalog (2026-12-10) that the
  owner has not yet confirmed.
- **Standing of the fields.** Why holds the owner's words. Every entry's Builder's question,
  Challenger's test and Applies at were drafted with the catalog, from the rule, the owner's
  reasons and the reviewer's former attack list. They are working wording that never overrides a
  rule: where they seem to, the rule wins and the gap is a finding. A finding under a *Proposed*
  entry is reported and labelled proposed, and cannot alone fail a review until the owner
  confirms the entry; a finding under any other entry can.
- **Applies at** is one range of the design ladder, whose layers in order are domain, system,
  service, module, interfaces, implementation (`workflow:design-doc` Rule 1): from the first
  layer where the Challenger's test can run to the last.

## Shape and boundaries

### Good architecture simplifies implementation and maintenance
- **Why:** "A good architecture can survive a bad engineer"; Code Complete and Fowler are the
  owner's touchstones. A diagram costs the owner a minute, a landed module a rewrite. In a private
  project, five modules were designed inside implementer prompts the owner never saw, and a digest
  design churned through three rounds until one question of the owner's collapsed it: "why would
  a sha digest leak into the [project's] server?" The owner wants to argue the shape before code,
  and welcomes redlines. Decide small, challenge at once, implement fresh: a context that both
  decides and grades will anchor ("the long horizon is the enemy", the owner's original global
  CLAUDE.md).
- **Builder's question:** What is the domain cut and shape (boundaries, contracts, state owners)?
- **Challenger's test:** Find a boundary, contract or state owner that the page does not show and
  code would have to invent. Many findings mean the domain cut is wrong: name the cut.
- **Applies at:** domain to implementation

### Make the failure class impossible
- **Why:** The owner reads a fix that ripples across call sites as a coupling defect, not a big
  patch (in a private project: "I ALWAYS prefer a clean solution over a quick one"). In another
  private project the owner stopped a one-line change mid-debug: the owner wanted "one coherent
  architectural decision over a sequence of small 'this should work' patches". A class fix there
  also closed a dormant third instance of the same gap before it fired. The first project's answer
  to "quick or clean?" was sequencing: what lands safely now, and what gets designed right.
- **Builder's question:** Which failure class does this close, and what excludes the whole class?
- **Challenger's test:** Name a sibling instance left open, with where it lives.
- **Applies at:** domain to implementation

### Guarantees, strongest first
- **Why:** The owner wants principles encoded "as artifacts, orderings, forced questions, and
  mechanical impossibilities, never adjectives". One private project's safety model: the one
  function with the risky side effect accepts only a value whose constructor is private, so no
  other code can express the call.
- **Builder's question:** What is the strongest level holding each invariant, and which callers
  (test and e2e harnesses included) does a new fail-closed default on a widely called factory
  break?
- **Challenger's test:** Find an invariant held by a test, convention or comment that a type or
  constructor could hold. A new fail-closed default on a widely called factory breaks every caller
  that predates it, test and e2e harnesses that build the real object included: demand a grep of
  every call site.
- **Applies at:** system to implementation

### Depend on abstractions across boundaries
- **Why:** From a private project: "a safety or correctness guarantee that can't be tested is not
  a guarantee", so its safety logic sits in pure functions an assertion runner checks. photo-wall
  keeps domain and time logic free of GStreamer, GTK, Immich and hardware APIs; another private
  project keeps the domain pure over ports so the database driver can change. A **seam** is where
  a boundary is crossed or behaviour varies; the number of implementations is not the test.
- **Builder's question:** At each seam, which interface is each caller injected with, where do
  effects live, and does any node depend on another node of its own layer?
- **Challenger's test:** Find domain logic reaching a concrete class or I/O, or an edge between two
  nodes in the same layer (sibling coupling) where a dependency graph is present.
- **Applies at:** system to implementation

### Deep module
- **Rule:** A module's interface is its whole contract (signatures, invariants, error modes,
  performance class), and it delivers much behaviour per unit of that contract.
  From the owner's review vocabulary.
- **Why:** A knob per behaviour makes a module shallow however much it hides.
- **Builder's question:** What does it hide, and what is its whole contract?
- **Challenger's test:** The **deletion test**: if the module were deleted and its body inlined at
  each call site, would total complexity fall? Merged responsibilities count as complexity, so a
  single-purpose module usually survives even with one caller. An interface missing error modes,
  invariants or ordering constraints is a finding: a signature alone is not a contract.
- **Applies at:** system to implementation

### Altitude tree
- **Rule:** New code goes where the first yes puts it: (1) intrinsic to this one feature in every
  environment: with the feature; (2) a pattern with its own single responsibility: a shared module
  named for the pattern, never the first app, differences arriving as parameters, never
  conditionals on the consumer, the first consumer migrated in the same change; (3) a mechanical
  wrapper over a platform primitive, shared type or constant: the lowest shared layer; (4)
  everything else is wiring: the composition root, which composes and does not compute.
  From the owner's review vocabulary.
- **Builder's question:** Which step places each new piece of code?
- **Challenger's test:** Find code above or below its first yes; name the step ("altitude tree
  step 2").
- **Applies at:** module to implementation

### DRY and SOLID
- **Why:** "I value DRY and SOLID much more than YAGNI. Good design means modular components that
  Do One Thing Well." In a private project the owner kept a one-consumer library component after a
  reviewer failed it on a second-consumer rule. Another: "everything is simpler when code is
  properly compartmentalized." photo-wall's statement of it: reuse never means coupling
  independent modules or sharing mutable state. In a private project a value two components shared
  became one wired output, and a contract two of them needed became a general type in the shared
  library, not one app's type. **Rule of two:** a value at one site lives there; at two or more
  sites it gets a name and a home.
- **Builder's question:** What is each part's one responsibility, and the one home of each rule,
  value and policy, in docs and code?
- **Challenger's test:** Find duplicated logic or rules, an unnamed value at two sites, or a module
  or shared primitive that mixes responsibilities or branches on which consumer calls it.
  Duplication between units means a missed primitive: name its home.
- **Applies at:** domain to implementation

### Policy leaks
- **Rule:** A caller talks to one decision point and cannot tell whether a mode is on. A required
  dependency is enforced at boot; an optional one degrades by a named policy, never by callers
  detecting its absence. One of the owner's review lenses.
- **Why:** A private project expressed one mode switch three ways (conditional wiring, a flag
  branch, substitutable classes); its reported bug was small, yet the design half of the
  investigation found six real findings. An optional dependency whose absence meant three
  different things behind one `?:` is the recurring shape.
- **Builder's question:** Where is each mode's one decision point, and what is each optional
  dependency's named policy?
- **Challenger's test:** Can any caller detect a mode, through a config flag, a conditional mount,
  an optional dependency being absent, a nullable return, or middleware that is or is not
  installed? Enumerate every place that decides, defaults or short-circuits the same behaviour;
  two deciders can disagree. Separate structurally guaranteed from currently true.
- **Applies at:** system to implementation

### Built for extension
- **Rule:** A likely next change, drawn from the domain model and the owner's goals and never
  imagined, lands in one module. §Right-size still forbids speculative surface, and seams sit
  where behaviour varies today. *Proposed*, from the guidance below.
- **Why:** The owner, 2026-12-10 (guidance): "my development philosophy is that good architecture
  is the most important aspect of producing quality software. an elegant architecture has proper
  domain abstractions (following domain driven design) and produces an elegant interface for
  extension and UX composition."
- **Builder's question:** Which two or three changes does the domain make likely next, and which
  module does each touch?
- **Challenger's test:** Before reading the builder's list, draw two or three likely changes from
  the domain model and the owner's goals, apply each, and count the modules it touches. A change
  that crosses modules is a finding about the cut. A hook or option for a change the domain does
  not suggest fails §Right-size.
- **Applies at:** system to implementation

## Domain and state

### Coordinate by events, never timers
- **Why:** photo-wall, 2026-10-23/24: of four bad proposals in one design round, the owner listed
  "Using timers to prepare and schedule, rather than events" (the rest follow).
- **Builder's question:** Which event drives each transition, and who emits it?
- **Challenger's test:** Find a timer, poll or guessed start time standing in for an event.
- **Applies at:** domain to implementation

### One concept, one domain
- **Why:** The same design round: "Trying to derive node health from 'ready' events even
  though health is clearly a distinct concept".
- **Builder's question:** Which domain owns and judges each concept? One state machine per
  lifecycle domain.
- **Challenger's test:** Find one concept's state read off another's signals (health from
  readiness).
- **Applies at:** domain to implementation

### A shared domain has one model
- **Why:** The same design round: "Assuming different planning/preparation flows for central vs
  the nodes, even though it's part of a shared domain and all of the fleet is involved".
- **Builder's question:** Where is the one definition of each process spanning components?
- **Challenger's test:** Find a flow forked per component where the process is one shared domain.
- **Applies at:** domain to implementation

### Self-sufficient participants
- **Rule:** Distributed participants are designed self-sufficient; a coordinator is not the core.
  Owner, 2026-10-24 (guidance), quoted in Why.
- **Why:** The same design round: "Continuing to treat Central as the core system, when the
  Players should be designed as self-sufficient".
- **Builder's question:** What does each participant do without the coordinator?
- **Challenger's test:** Find a central service treated as the core.
- **Applies at:** domain to implementation

### Trace every invariant to the owner before encoding it
- **Why:** The same design round traced the photo locks and "a started cue is immutable" to
  agent-written founding docs the owner approved wholesale: "some implicit requirements were added
  along the way that i never approved", about 700 lines guarding "some integrity that doesn't
  actually matter".
- **Builder's question:** Which dated owner quote does each invariant rest on? One with none is an
  assumption: verify it with the owner before the design rests on it.
- **Challenger's test:** Find an invariant with no owner sentence behind it that the design spends
  machinery enforcing.
- **Applies at:** domain to implementation

### One source of truth per piece of state
- **Why:** A private project kept live sessions in a map that a read path preferred over the
  database row, so the API contradicted the database. photo-wall: "'healthy' does NOT equal
  'everything is in the cache'"; a server that answered ready while a read of an evicted file
  failed broke a requirement. In-memory authority is also what blocks running two copies.
- **Builder's question:** Which store is each state's source? Does all hold with the cache empty?
- **Challenger's test:** Find a read path that prefers a cache, or two writers of the same state
  with no defined order.
- **Applies at:** domain to implementation

### Every persisted record carries audit fields
- **Why:** 2026-10-24: "Having a 'who created this' is such a natural aspect of good database
  design that it should have been there from the start"; "This is a tenant of good database
  design."
- **Builder's question:** Does each persisted record carry the four fields as its own columns,
  written by persistence, or is it an append-only event row carrying its actor and time?
- **Challenger's test:** Find a record without them that is not such an event row, or audit data
  derived from other data.
- **Applies at:** system to implementation

### Persistence lives behind repositories
- **Why:** 2026-10-24: "Soft delete is allowed, where appropriate. Don't preclude the technique.";
  "all db operations should be contained within data/repository/ORM/ODM layers backed by
  soft-delete libraries"; "This concept is related to good domain-driven-design practices where
  we must build clean layers of abstractions".
- **Builder's question:** Which repository owns each aggregate, and which library or ORM feature
  applies each cross-cutting persistence concern the design has?
- **Challenger's test:** Find database work outside a repository, or a cross-cutting concern
  hand-written per query.
- **Applies at:** system to implementation

### Concepts
- **Rule:** `rules:global` §The owner's language; `rules:owner-conversation` holds its reasons.
- **Builder's question:** Is every noun defined or in a new-terms table? One plain method per
  question?
- **Challenger's test:** Find an undefined noun, a renamed term, new infrastructure where an
  existing transport carries it, a generic `apply(change)`, or two methods for one question.
- **Applies at:** domain to implementation

## Choosing and sizing

### Prior art first
- **Why:** "What are the design patterns and prior art that exist to solve this problem? Our goal
  is not to reinvent the wheel, but to build on the shoulders of giants." In photo-wall an
  architect given a menu of mechanisms built a bespoke leader election; four review rounds patched
  it before the owner named the standard answer (competing consumers on the Postgres queue already
  running). In a private project two agents agreed a framework workaround was "structurally
  necessary" until a third tested the framework's own idiom against its official docs. The owner
  leans to off-the-shelf tools and wants custom code justified with measurements.
- **Builder's question:** Which problem class is this (work queue, idempotent job, lease and
  fencing token, content-addressed or read-through cache, outbox), what do mature systems do, and
  what does the repo already run?
- **Challenger's test:** Which established pattern or mature tool does the design reinvent or
  depart from without a reason? Where the design or the repo calls a non-idiomatic pattern
  "necessary", test the framework's official idiom against its official docs: repo docs and
  errata are claims, and a reviewer who trusts the architect's framing shares its blind spot.
- **Applies at:** domain to implementation

### Right-size
- **Why:** A small helper service grew to +3,130 lines over three review rounds; a ~300-line
  design met every ask ("a lot of code for something that sounds like a small problem"). A 2-bug
  fix grew into a 21-bead protocol redesign ("gone off the rails"). The owner ranks by value per
  unit of new surface: a 15-file kit was "too many changes at once". Adversarial reviews attack
  whatever exists, so defending a big design breeds more code: hence the smallest design first.
  The counterweight: "I don't want good code removed just to save lines in the diff." Cut dead,
  duplicated or reinvented code; keep construction-time guarantees, well-factored modules and
  tests that catch distinct behaviours.
- **Builder's question:** Which literal ask justifies each addition?
- **Challenger's test:** Which machinery serves no stated ask? Is there a fundamentally simpler
  shape?
- **Applies at:** domain to implementation

### State costs, don't sell
- **Builder's question:** What does each alternative give up, leave uncovered and defer?
- **Challenger's test:** A design with no stated cost has not been thought through.
- **Applies at:** domain to implementation

### Goal-oriented
- **Why:** agentfs, 2026-11-12, guidance. agentfs's module cut was designed, reviewed and critiqued
  step by step, yet no step delivered one of the owner's stated end goals, one engine: the
  completeness critic had checked the plan only against itself. The owner: "'goal oriented' is a
  good rubric for any workflow process to consider. And that should be applied to my
  mcurcio/skills skills". A plan consistent with itself can still miss the point.
- **Builder's question:** What are the end goals, and which step delivers each?
- **Challenger's test:** List the end goals from the problem evidence, not from the design, and
  name the step (in coherence mode, the change) that delivers each. An unowned goal is a finding;
  a design checked only against itself is unreviewed.
- **Applies at:** domain to implementation

### The spec is the source of truth
- **Builder's question:** Does the work match the agreed spec, and where did it prove the spec
  wrong?
- **Challenger's test:** Find a silent divergence from an agreed higher layer, the spec or a frozen
  page.
- **Applies at:** system to implementation

### No backwards compatibility
- **Why:** The owner has said it many times. In a private project a fix landed behind a config flag
  that defaulted to the old behaviour, making the fix opt-in; the owner called that out as
  compatibility machinery. When a change breaks callers or tests built on the old behaviour, the
  owner wants them updated: the breakage surfacing is correct. A real ordering consequence goes to
  the owner as a scope question. rasl's working agreement says the same about aliases and shims.
- **Builder's question:** Does the change update every caller and test it breaks?
- **Challenger's test:** Find a default-to-old flag, dual path, alias or shim nobody asked for.
- **Applies at:** system to implementation

### The Architects rule
- **Why:** An architect handed file:line and "generalize the existing X" designed a boot recovery
  that marked a workload stopped and then adopted it back if its process was still alive: a race
  that existed only because the model guessed before it knew. The owner's shape was ground truth
  first. So inheriting the code's flaws is a finding; departing from the code is not.
- **Builder's question:** What does the code constrain, and where does the shape depart from it, at
  what cost?
- **Challenger's test:** Flag a design that inherits the current code's structural flaws, or
  generalizes what is there without an argument. A departure is not a finding by itself.
- **Applies at:** domain to implementation

## Consumers

The owner, 2026-12-10 (guidance): "UX is an important part of this process as well -- and im also
referring to developer experience in addition to end user experience. IMHO, to properly review UX,
agents need to assume the position of consumers who are well versed with the target domain subject
matter, and then review the proposal/design/implementation/etc from that perspective." Every entry
here is *Proposed*, worded from that guidance.

**The consumer test**, used by the entries below: as a consumer fluent in the domain, holding only
the public surface, perform the top tasks. A finding is the task, where it stalled, and what inside
knowledge it needed; opinions are not findings.

### Consumer profiles
- **Rule:** A project profiles each kind of consumer (end user; developer who integrates or
  extends; operator) at the domain layer, beside its glossary: **who** (role, domain fluency);
  **what they hold** (only the public surface: UI, API and docs, CLI, messages); **top tasks**;
  **what they care about**. *Proposed.*
- **Builder's question:** Who consumes this, and what are their top tasks? With no profiles yet,
  name the consumers and top tasks assumed, labelled assumed.
- **Challenger's test:** Are the consumers and their top tasks named, and do they come from the
  problem evidence, not from the design?
- **Applies at:** domain

### Usable from the interface alone
- **Rule:** A consumer completes the top tasks holding only the public surface. *Proposed.*
- **Builder's question:** What are the consumer's code or steps for each top task, written before
  the signatures?
- **Challenger's test:** The consumer test.
- **Applies at:** system to implementation

### Easy to use right, hard to use wrong
- **Rule:** The consumer's side of §Make the failure class impossible: the surface refuses its
  likeliest misuse. *Proposed.*
- **Builder's question:** What refuses each surface's likeliest misuse (a type, a required
  argument, a safe default)?
- **Challenger's test:** The consumer test, trying the likeliest misuses too.
- **Applies at:** system to implementation

### Composable
- **Rule:** Surfaces combine for a top task without glue. *Proposed.*
- **Builder's question:** Which top tasks combine surfaces, and do they fit (shared types, no
  hidden order)?
- **Challenger's test:** The consumer test on a task needing two surfaces; show the glue.
- **Applies at:** system to implementation

### Speaks the domain's language
- **Rule:** Every name a consumer sees (methods, labels, messages) is the domain's word; nouns
  follow §Concepts. *Proposed.*
- **Builder's question:** Which consumer-visible name is not the domain's word?
- **Challenger's test:** The consumer test; list each name the consumer had to translate.
- **Applies at:** domain to implementation

### Errors are part of the experience
- **Rule:** Each error tells the consumer, in domain terms, what went wrong and what to do.
  *Proposed.*
- **Builder's question:** What does the consumer see for each error mode?
- **Challenger's test:** The consumer test with each likely failure provoked.
- **Applies at:** system to implementation
