---
name: owner-design
description: The owner's design principle catalog - why the owner holds these design rules, and how the owner judges a design. One entry per principle - where its rule lives, the owner's reasons, named prior art, the builder's question, the challenger's test, the layers it applies at - covering the design philosophy in the `rules:global` rules (architecture first, class not instance, DRY and SOLID over YAGNI, pure core, prior art, right-size, goal-oriented, one source of truth, no backwards compatibility, the Architects rule), the owner's review lenses, the review vocabulary (deep modules, deletion test, seams, altitude tree, rule of two), and consumer and developer experience (consumer profiles). Use when designing a system, module or interface, cutting boundaries, reviewing a design, or deciding whether to extract, share, keep or delete code.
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
  has no Rule line: global holds the rule in one line, which every reader has loaded, and the
  entry's **The rest** line, where there is one, adds to it and binds too. Every other entry
  has a **Rule** line with the rule and its source: an owner's dated quote, the owner's review
  vocabulary or review lenses, or *Proposed*, an entry new with the catalog (2026-12-10) that the
  owner has not yet confirmed.
- **Standing of the fields.** Why is the general reason; Prior art points at established patterns,
  `Name (Author, Source)`. The owner holds the owner's words. Where it stops holds the owner's
  words, or says the owner has stated no limit and labels any open question as the catalog's, not
  the owner's. Why, Prior art, Builder's question, Challenger's test and Applies at were drafted for
  the catalog and never override a rule: where they seem to, the rule wins and the gap is a finding.
  A finding under a *Proposed* entry is reported and labelled proposed, and cannot alone fail a
  review until the owner confirms the entry; a finding under any other entry can.
- **Prior art names known answers, never required ones.** A design may leave a named pattern unused
  when it says why; a bespoke mechanism with no stated reason is still a §Prior art first finding,
  and a pattern applied where nothing calls for it fails §Right-size. Which prior art fits which
  entry is the catalog's mapping, proposed until the owner confirms it. Where a source and the
  owner's rule differ, the rule wins.
- **An entry with no Where it stops has no stated limit** beyond its rule's own text in
  `rules:global`, its The rest line or its Rule line. A case the rule seems not to fit is a question for the owner, never a licence.
- **Applies at** is one range of the design ladder, whose layers in order are domain, system,
  service, module, interfaces, implementation (`workflow:design-doc` Rule 1): from the first
  layer where the Challenger's test can run to the last.
- **Cases and sources:** `reference/cases.md` (where the rules came from) and
  `reference/sources.md` (where each citation was checked) in this skill's folder, opened on demand.

## Shape and boundaries

### Good architecture simplifies implementation and maintenance
- **Why:** A wrong boundary is cheap to redraw on a diagram and costly once code depends on it, so
  the shape is argued before it is built.
- **Prior art:** Managing complexity as software's primary technical imperative (McConnell, Code
  Complete 2, ch. 5); Design Stamina Hypothesis (Fowler, bliki)
- **The owner:** "A good architecture can survive a bad engineer"
- **Builder's question:** What is the domain cut and shape (boundaries, contracts, state owners)?
- **Challenger's test:** Find a boundary, contract or state owner that the page does not show and
  code would have to invent. Many findings mean the domain cut is wrong: name the cut.
- **Applies at:** domain to implementation

### Make the failure class impossible
- **The rest:** A convention someone must remember is not a fix.
- **Why:** A patched instance leaves its siblings to fail later, and a fix every call site must
  remember is a convention, not a guarantee.
- **Prior art:** Make illegal states unrepresentable (Minsky, "Effective ML Revisited"); Parse,
  don't validate (King); against the smell Shotgun Surgery (Fowler, Refactoring, ch. 3)
- **The owner:** "I ALWAYS prefer a clean solution over a quick one" (a private project); "one
  coherent architectural decision over a sequence of small 'this should work' patches" (a private
  project)
- **Builder's question:** Which failure class does this close, and what excludes the whole class?
- **Challenger's test:** Name a sibling instance left open, with where it lives.
- **Applies at:** domain to implementation

### Guarantees, strongest first
- **Why:** The earlier a guarantee is enforced, the fewer people must remember it: a type or a
  private constructor cannot be forgotten, a convention can.
- **Prior art:** Fail Fast (Shore, IEEE Software); Defensive Programming (McConnell, Code
  Complete 2, ch. 8); Parse, don't validate (King)
- **The owner:** principles encoded "as artifacts, orderings, forced questions, and mechanical
  impossibilities, never adjectives"
- **Builder's question:** What is the strongest level holding each invariant, and which callers
  (test and e2e harnesses included) does a new fail-closed default on a widely called factory
  break?
- **Challenger's test:** Find an invariant held by a test, convention or comment that a type or
  constructor could hold. A new fail-closed default on a widely called factory breaks every caller
  that predates it, test and e2e harnesses that build the real object included: demand a grep of
  every call site.
- **Applies at:** system to implementation

### Depend on abstractions across boundaries
- **The rest:** Never on a concrete class. Effects live in adapters at the edges.
- **Why:** Logic that reaches a concrete class or does I/O is hard to test or replace alone. A
  **seam** is where a boundary is crossed or behaviour varies; the number of implementations is not
  the test.
- **Prior art:** Dependency Inversion Principle (Martin, "The Principles of OOD"); Ports and
  Adapters (Cockburn, "Hexagonal Architecture"); Gateway and Separated Interface (Fowler, PoEAA);
  Keep Coupling Loose (McConnell, Code Complete 2, ch. 5)
- **The owner:** "a safety or correctness guarantee that can't be tested is not a guarantee" (a
  private project)
- **Builder's question:** At each seam, which interface is each caller injected with, where do
  effects live, and does any node depend on another node of its own layer?
- **Challenger's test:** Find domain logic reaching a concrete class or I/O, or an edge between two
  nodes in the same layer (sibling coupling) where a dependency graph is present.
- **Applies at:** system to implementation

### Deep module
- **Rule:** A module's interface is its whole contract (signatures, invariants, error modes,
  performance class), and it delivers much behaviour per unit of that contract.
  From the owner's review vocabulary.
- **Why:** Each thing a caller must know is a cost paid at every call site. A knob per behaviour
  makes a module shallow however much it hides.
- **Prior art:** Deep and shallow modules (Ousterhout, A Philosophy of Software Design); Hide
  Secrets (Information Hiding) and Aim for Strong Cohesion (McConnell, Code Complete 2, ch. 5)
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
- **Why:** Code placed too high is duplicated by the next feature; placed too low, it drags one
  feature's needs into a layer everyone shares.
- **Prior art:** Composition Root, for step 4 (Seemann)
- **Builder's question:** Which step places each new piece of code?
- **Challenger's test:** Find code above or below its first yes; name the step ("altitude tree
  step 2").
- **Applies at:** module to implementation

### DRY and SOLID
- **The rest:** YAGNI may remove unused features and speculative surface; it never justifies duplicated
  logic, a merged responsibility, or failing a well-factored module for having one consumer. Values
  that must vary independently are not duplicates. Owner, 2026-10-08: "DRY and SOLID are always
  important".
- **Why:** A rule with two homes gets changed in one and not the other; a module with two
  responsibilities changes for two reasons and breaks one each time. **Rule of two:** a value at one
  site lives there; at two or more sites it gets a name and a home. Reuse never means coupling independent
  modules or sharing mutable state.
- **Prior art:** DRY (Hunt and Thomas, The Pragmatic Programmer); the Single Responsibility
  Principle (Martin, "The Principles of OOD"); against the smells Duplicated Code and Divergent
  Change (Fowler, Refactoring, ch. 3); Beck Design Rules, where no duplication ranks above fewest
  elements (Fowler, bliki). The owner's rule wins over Yagni (Fowler, bliki) wherever Yagni would
  excuse duplication or a merged responsibility.
- **The owner:** 2026-07-15: "I value DRY and SOLID much more than YAGNI. Good design means modular
  components that Do One Thing Well."; "everything is simpler when code is properly compartmentalized." (a
  private project)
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
- **Why:** Every caller that can tell which mode is on becomes a second place that decides, and
  two deciders can disagree.
- **Prior art:** Toggle Router, one place that holds the decision so that callers do not (Hodgson,
  "Feature Toggles"); Special Case (Fowler, PoEAA)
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
- **Why:** A design that takes its likely next change in one module keeps the cost of a change in
  proportion to the change.
- **Prior art:** Open-Closed Principle (Martin, "The Principles of OOD"); Identify Areas Likely to
  Change (McConnell, Code Complete 2, ch. 5); against the smell Speculative Generality (Fowler,
  Refactoring, ch. 3)
- **The owner:** 2026-12-10 (guidance): "my development philosophy is that good architecture is
  the most important aspect of producing quality software. an elegant architecture has proper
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
- **The rest:** Anything that stands in for an event this way is a race. Owner, 2026-10-24: "It's all
  event driven".
- **Why:** A timer guesses when another part has finished; when the guess is wrong the two parts
  race. An event is the fact itself.
- **Prior art:** Event Notification (Fowler, "What do you mean by 'Event-Driven'?");
  Event-Driven Consumer over Polling Consumer, and Publish-Subscribe Channel (Hohpe and Woolf,
  Enterprise Integration Patterns)
- **Where it stops:** No limit stated by the owner. Open question (the catalog's, not the owner's):
  whether a clock time the domain itself names, such as a reminder due at 09:00, counts as an event.
  Ask; do not decide.
- **Builder's question:** Which event drives each transition, and who emits it?
- **Challenger's test:** Find a timer, poll or guessed start time standing in for an event.
- **Applies at:** domain to implementation

### One concept, one domain
- **The rest:** For example, never health from readiness. Each domain has its own judge. Owner,
  2026-10-24.
- **Why:** A signal answers the question it was built for; read as the answer to another
  question, it is wrong whenever the two differ (ready is not healthy).
- **Prior art:** Bounded Context (Evans, Domain-Driven Design Reference; Fowler, bliki); liveness
  versus readiness probes (Kubernetes docs)
- **Builder's question:** Which domain owns and judges each concept? One state machine per
  lifecycle domain.
- **Challenger's test:** Find one concept's state read off another's signals (health from
  readiness).
- **Applies at:** domain to implementation

### A shared domain has one model
- **The rest:** Every participant in one process runs one shared definition of it: one state machine,
  one contract.
- **Why:** Two definitions of one process drift apart, and every difference is a bug where the
  participants meet.
- **Prior art:** Ubiquitous Language and Shared Kernel (Evans, Domain-Driven Design Reference);
  Canonical Data Model (Hohpe and Woolf, Enterprise Integration Patterns)
- **Builder's question:** Where is the one definition of each process spanning components?
- **Challenger's test:** Find a flow forked per component where the process is one shared domain.
- **Applies at:** domain to implementation

### Self-sufficient participants
- **Rule:** Distributed participants are designed self-sufficient; a coordinator is not the core.
  Owner, 2026-10-24 (guidance); the quote is in `reference/cases.md`.
- **Why:** A participant that needs the coordinator for every step stops when the coordinator
  does, and the coordinator becomes where all the logic gathers.
- **Prior art:** none named yet
- **Builder's question:** What does each participant do without the coordinator?
- **Challenger's test:** Find a central service treated as the core.
- **Applies at:** domain to implementation

### Trace every invariant to the owner before encoding it
- **The rest:** This holds for a rule in a requirements doc too: verify it before a design rests on it
  or code enforces it. Owner, 2026-10-23.
- **Why:** An invariant with no owner sentence behind it is an assumption that may be wrong. It
  still costs machinery to enforce, and the machinery outlives the memory of who wanted it.
- **Prior art:** Requirements Prerequisite (McConnell, Code Complete 2, ch. 3)
- **The owner:** "some implicit requirements were added along the way that i never approved" (the
  design round of 2026-10-23/24)
- **Builder's question:** Which dated owner quote does each invariant rest on? One with none is an
  assumption: verify it with the owner before the design rests on it.
- **Challenger's test:** Find an invariant with no owner sentence behind it that the design spends
  machinery enforcing.
- **Applies at:** domain to implementation

### One source of truth per piece of state
- **The rest:** That holds for a cache in memory or on disk; correctness and health hold with the cache
  empty.
- **Why:** Two places that hold one fact will at some point disagree, so one of them must win. A
  cache is allowed; it never wins over its source. Authority held in memory also blocks running two
  copies of a service.
- **Prior art:** none named yet
- **Builder's question:** Which store is each state's source? Does all hold with the cache empty?
- **Challenger's test:** Find a read path that prefers a cache, or two writers of the same state
  with no defined order.
- **Applies at:** domain to implementation

### Every persisted record carries audit fields
- **Rule:** `rules:persistence` §Every persisted record carries audit fields. Owner, 2026-10-24.
- **Why:** Who made or changed a record cannot be rebuilt reliably afterwards from permissions,
  history or logs; it is cheap only when written with the record.
- **Prior art:** Framework auditing, for example @CreatedBy, @CreatedDate, @LastModifiedBy and
  @LastModifiedDate (Spring Data JPA)
- **The owner:** 2026-10-24: "Having a 'who created this' is such a natural aspect of good
  database design that it should have been there from the start"
- **Builder's question:** Does each persisted record carry the four fields as its own columns,
  written by persistence, or is it an append-only event row carrying its actor and time?
- **Challenger's test:** Find a record without them that is not such an event row, or audit data
  derived from other data.
- **Applies at:** system to implementation

### Persistence lives behind repositories
- **Rule:** `rules:persistence` §Persistence lives behind repositories. Owner, 2026-10-24.
- **Why:** Database work scattered through the domain cannot be changed in one place, and a
  cross-cutting concern written per query is forgotten in one of them.
- **Prior art:** Repository, Data Mapper, Unit of Work (Fowler, PoEAA); Layered Architecture (Evans,
  Domain-Driven Design Reference); Global Query Filters (EF Core)
- **The owner:** 2026-10-24: "all db operations should be contained within data/repository/ORM/ODM
  layers backed by soft-delete libraries"; "Soft delete is allowed, where appropriate. Don't
  preclude the technique."
- **Builder's question:** Which repository owns each aggregate, and which library or ORM feature
  applies each cross-cutting persistence concern the design has?
- **Challenger's test:** Find database work outside a repository, or a cross-cutting concern
  hand-written per query.
- **Applies at:** system to implementation

### Concepts
- **Rule:** Every noun is a defined project term or sits in a new-terms table (definition, why
  needed, which existing term it could be). Keep existing names; integration concepts stay at the
  consumer edge; map a new owner word to an existing term out loud and ask to confirm. No new
  infrastructure where an existing transport carries it; contracts are plain named methods, one per
  question, never a generic `apply(change)`. `rules:owner-conversation` holds its reasons.
- **Why:** A reader who meets two names for one thing assumes two things, and an undefined noun
  makes every reader guess.
- **Prior art:** Ubiquitous Language and Intention-Revealing Interfaces (Evans, Domain-Driven Design
  Reference); The Power of Variable Names (McConnell, Code Complete 2, ch. 11)
- **Builder's question:** Is every noun defined or in a new-terms table? One plain method per
  question?
- **Challenger's test:** Find an undefined noun, a renamed term, new infrastructure where an
  existing transport carries it, a generic `apply(change)`, or two methods for one question.
- **Applies at:** domain to implementation

## Choosing and sizing

### Prior art first
- **The rest:** A framework idiom counts, taken from its official docs. A repo doc calling a
  non-idiomatic pattern "necessary" is a claim to test, not proof.
- **Why:** An established pattern carries years of found failure modes; a bespoke mechanism meets
  them one review round at a time. Custom code is justified with measurements against the
  established answer.
- **Prior art:** Look for Common Design Patterns (McConnell, Code Complete 2, ch. 5); Choose
  Boring Technology (McKinley); for two of the classes below: Competing Consumers (Hohpe and
  Woolf), Transactional outbox (Richardson)
- **The owner:** "What are the design patterns and prior art that exist to solve this problem? Our
  goal is not to reinvent the wheel, but to build on the shoulders of giants."
- **Builder's question:** Which problem class is this (work queue, idempotent job, lease and
  fencing token, content-addressed or read-through cache, outbox), what do mature systems do, and
  what does the repo already run?
- **Challenger's test:** Which established pattern or mature tool does the design reinvent or
  depart from without a reason? Where the design or the repo calls a non-idiomatic pattern
  "necessary", test the framework's official idiom against its official docs: repo docs and
  errata are claims, and a reviewer who trusts the architect's framing shares its blind spot.
- **Applies at:** domain to implementation

### Right-size
- **The rest:** Justify every addition to that smallest design. Unrequested machinery is deleted, not
  hardened.
- **Why:** Every mechanism is surface to review, test and maintain, and a review attacks whatever
  exists, so defending a large design breeds more of it. Rank additions by value per unit of new
  surface. Cut dead, duplicated or reinvented code; keep construction-time guarantees, well-factored
  modules and tests that catch distinct behaviours.
- **Prior art:** Yagni, for presumptive features (Fowler, bliki); Speculative Generality (Fowler,
  Refactoring, ch. 3); Beck Design Rules, fewest elements after no duplication (Fowler, bliki)
- **The owner:** "a lot of code for something that sounds like a small problem"; "too many changes
  at once" (of a fifteen-file change)
- **Where it stops:** The owner: "I don't want good code removed just to save lines in the diff."
- **Builder's question:** Which literal ask justifies each addition?
- **Challenger's test:** Which machinery serves no stated ask? Is there a fundamentally simpler
  shape?
- **Applies at:** domain to implementation

### State costs, don't sell
- **Why:** Every design gives something up; a reader shown only benefits cannot weigh it against
  the alternatives.
- **Prior art:** Consequences in an Architecture Decision Record (Nygard, "Documenting
  Architecture Decisions")
- **Builder's question:** What does each alternative give up, leave uncovered and defer?
- **Challenger's test:** A design with no stated cost has not been thought through.
- **Applies at:** domain to implementation

### Goal-oriented
- **The rest:** An unowned goal is a finding. Owner, 2026-11-12 (guidance).
- **Why:** A plan can agree with itself and still miss the point; only a check against the stated
  goals finds a goal no step delivers.
- **Prior art:** Impact Mapping, where each deliverable traces through an impact to a goal (Adzic)
- **Builder's question:** What are the end goals, and which step delivers each?
- **Challenger's test:** List the end goals from the problem evidence, not from the design, and
  name the step (in coherence mode, the change) that delivers each. An unowned goal is a finding;
  a design checked only against itself is unreviewed.
- **Applies at:** domain to implementation

### The spec is the source of truth
- **Why:** When code and spec disagree in silence, nobody knows which one is the choice, and the
  next reader trusts the wrong one.
- **Prior art:** Design by Contract (Meyer, "Applying 'Design by Contract'")
- **Builder's question:** Does the work match the agreed spec, and where did it prove the spec
  wrong?
- **Challenger's test:** Find a silent divergence from an agreed higher layer, the spec or a frozen
  page.
- **Applies at:** system to implementation

### No backwards compatibility
- **The rest:** No default-to-old flags or dual paths. The PR is the gate; `git revert` is the undo.
- **Why:** A flag that defaults to the old behaviour makes the new behaviour opt-in, and a dual path
  doubles what must be tested and kept. While the owner is the only consumer, breakage that surfaces
  in callers and tests is correct: update them. A real ordering consequence goes to the owner as a
  scope question.
- **Prior art:** For a migration, once the owner asks for one: Parallel Change, also called expand
  and contract (Sato, martinfowler.com); deprecation before removal (Semantic Versioning)
- **Where it stops:** The owner, 2026-12-10 (guidance): "i only "dont care" when im the only
  consumer of a project. if its in production with other humans/systems depending on it, then we can
  start considering migration strategies"
- **Builder's question:** Who consumes this besides the owner, and is it in production? If so, has
  the owner been asked how to migrate them? With the owner alone: does the change update every
  caller and test it breaks?
- **Challenger's test:** Find a default-to-old flag, dual path, alias or shim nobody asked for; or a
  breaking change to something others depend on in production that was not raised with the owner.
- **Applies at:** system to implementation

### The Architects rule
- **The rest:** Owner, 2026-10-08: "architects can have the full code, but their job is to bias
  towards best practices and design patterns and they should NOT over-index on code that is
  proposed". Argue for any choice to generalize what is there.
- **Why:** A design drawn from the existing code inherits its flaws and calls them constraints; the
  code shows what a change costs, not what is right. Establish ground truth before modelling: a
  design that guesses before it knows builds on the guess.
- **Prior art:** Iterate, under Design Practices (McConnell, Code Complete 2, ch. 5)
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
- **Why:** A surface cannot be judged easy or hard without naming who uses it and what they are
  trying to do.
- **Prior art:** Personas (Nielsen Norman Group, "Personas Make Users Memorable")
- **Builder's question:** Who consumes this, and what are their top tasks? With no profiles yet,
  name the consumers and top tasks assumed, labelled assumed.
- **Challenger's test:** Are the consumers and their top tasks named, and do they come from the
  problem evidence, not from the design?
- **Applies at:** domain

### Usable from the interface alone
- **Rule:** A consumer completes the top tasks holding only the public surface. *Proposed.*
- **Why:** A consumer has only the public surface; whatever needs inside knowledge works for its
  author and fails for everyone else.
- **Prior art:** Cognitive walkthrough (Nielsen Norman Group); Readme Driven Development
  (Preston-Werner)
- **Builder's question:** What are the consumer's code or steps for each top task, written before
  the signatures?
- **Challenger's test:** The consumer test.
- **Applies at:** system to implementation

### Easy to use right, hard to use wrong
- **Rule:** The consumer's side of §Make the failure class impossible: the surface refuses its
  likeliest misuse. *Proposed.*
- **Why:** Consumers take the path of least resistance; where the wrong use is the easy one, it
  becomes the common one.
- **Prior art:** "Make interfaces easy to use correctly and hard to use incorrectly" (Meyers, IEEE
  Software, 2004); the Pit of Success (Mariani)
- **Builder's question:** What refuses each surface's likeliest misuse (a type, a required
  argument, a safe default)?
- **Challenger's test:** The consumer test, trying the likeliest misuses too.
- **Applies at:** system to implementation

### Composable
- **Rule:** Surfaces combine for a top task without glue. *Proposed.*
- **Why:** Real tasks span more than one surface, and glue the consumer must write is design work
  left undone, repeated by every consumer.
- **Prior art:** Pipes and Filters (Hohpe and Woolf, Enterprise Integration Patterns); Closure of
  Operations (Evans, Domain-Driven Design Reference); Orthogonality (Hunt and Thomas, The Pragmatic
  Programmer)
- **Builder's question:** Which top tasks combine surfaces, and do they fit (shared types, no
  hidden order)?
- **Challenger's test:** The consumer test on a task needing two surfaces; show the glue.
- **Applies at:** system to implementation

### Speaks the domain's language
- **Rule:** Every name a consumer sees (methods, labels, messages) is the domain's word; nouns
  follow §Concepts. *Proposed.*
- **Why:** A consumer fluent in the domain reads its words at once; each invented name must be
  translated on every use.
- **Prior art:** Ubiquitous Language (Evans, Domain-Driven Design Reference; Fowler, bliki); Match
  Between the System and the Real World (Nielsen, usability heuristic 2)
- **Builder's question:** Which consumer-visible name is not the domain's word?
- **Challenger's test:** The consumer test; list each name the consumer had to translate.
- **Applies at:** domain to implementation

### Errors are part of the experience
- **Rule:** Each error tells the consumer, in domain terms, what went wrong and what to do.
  *Proposed.*
- **Why:** An error is the moment a consumer most needs the surface to explain itself; one that
  names no cause and no next step ends the task.
- **Prior art:** Help Users Recognize, Diagnose, and Recover from Errors (Nielsen, usability
  heuristic 9); Problem Details for HTTP APIs (RFC 9457)
- **Builder's question:** What does the consumer see for each error mode?
- **Challenger's test:** The consumer test with each likely failure provoked.
- **Applies at:** system to implementation
