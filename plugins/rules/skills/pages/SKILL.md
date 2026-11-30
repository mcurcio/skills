---
name: pages
description: How every page or report for the owner is presented, by its kind - request, decision, review, briefing, report or knowledge - and which delivery each kind gets (chat, an Artifact page, a GitHub PR, the repo). The kind declared on the page, what is asked or what happened first, options as comparison tables, every term linked to its definition with a one-line meaning, answers apart from open questions, what changed since the owner's last look, folded reference detail, a design pass (impeccable, where installed) and a cold read by a reader who saw no drafts before publishing. Load before writing or revising any page or report the owner will read.
---

# Pages for the owner

The owner, 2026-11-01: "when agents give me artifacts today, they are prose-heavy and difficult
to parse. a good designer would be useful in presenting those artifacts in a thoughtful
manner"; and "I would hope that any jargon and/or terms link out to definitions elsewhere,
including prior discussions or design docs or existing code interfaces, etc." These rules hold
for every page an agent makes for the owner. A design gate also follows `workflow:design-doc` (the
ladder and the canonical shape); a review report also follows `workflow:antipattern-review` §4.
The words themselves follow `rules:global` §The owner's language.

## 0. Kind first

The owner, 2026-11-30 (general guidance): "I'm always fine with agents publishing artifacts just
for posterity. Those are separate and distinct from the artifacts which are intending to ask
questions. We should stop calling them all "artifacts" and use more precise terminology to
describe the purpose of the docs, rather than the underlying "artifact" technology/delivery."
And: "I like "decision", "review", "request", "briefing", "report", "knowledge", etc. Can you
categorize using those terms?"; "i dont think all of these kinds deserve artifacts. For example
a "Request" could just be in chat. Make sure each kind of thing is represented by the best
possible technology choice".

So a page is named by its kind; "Artifact" names only how it is delivered. The mapping (picked
by the owner 2026-11-30, agent-worded; guidance: "yes, i like that mapping"):

| Kind | What the owner does | Delivered as | Falls back to |
|---|---|---|---|
| Request | Does or supplies something only he can | Chat (question card or one line) | Phone notification when away |
| Decision | Chooses among options | Chat for one question with a line or two of background; Artifact page with saved answers when the background needs a drawing or table (design gates always) | |
| Review | Approves, redirects or rejects something proposed or finished | GitHub PR for code, config and skill text; Artifact page for a proposal or design not yet in code | |
| Briefing | Understands a plan or design; nothing asked | Artifact page with a drawn picture; chat if ~10 lines | Folded into a decision page when a decision follows |
| Report | Learns what happened | Chat when short; Artifact page when long or recurring | A live dashboard for changing numbers |
| Knowledge | Keeps it for reference | The repo (skill, docs/, README, memory file) | Artifact page as a view of it, for posterity |

Prior art: the decision memo versus the information memo (one asks for a choice, the other only
informs); Diátaxis (tutorial, how-to, reference, explanation) for knowledge pages.

- **Every page declares its kind:** `<meta name="page-kind" content="decision">` in an HTML page,
  or `page-kind: decision` as the first line of a markdown page. A page's kind is one of
  `decision`, `review`, `briefing`, `report` or `knowledge`; a request never goes out as a page.
- The kind names what the page asks for. A "decision page" asks the owner to choose; his answers
  stay answers or the current choice, never "decisions" (`workflow:design-doc` Rule 2).

## 1. The first screen carries the point

- The first line names the page's kind, what the owner is asked and in what role (choosing,
  approving, reading only), or what happened.
- Then the summary that would let the owner act without scrolling: for a page with open questions, a table of
  each open question with the recommended answer and its cost, each row linking to its
  question; for a report, the result and its user impact.
- Everything else follows, in the order the owner needs it.

## 2. Options are comparison tables

- One table per question: a row per option with **gives**, **costs** and **what you'd see**
  (a concrete result in the owner's terms: the status line printed, the banner shown, what happens on
  the device or cluster). The recommended row is marked; the whole row selects the option.
- Above the table: one visible line that states the whole question and what the answer
  changes, so the owner can answer from it alone. Then a fold-out that holds only depth: the
  background that question needs, led by a diagram, table or image. The owner, 2026-11-30
  (general guidance): "The title of this question is just "Which pages must pass the publish
  check?" and I have to unfold the Background to read the actual question." A cell is a phrase,
  not a paragraph.

## 3. Answered apart from open

- An earlier answer of the owner's is shown as answered: the owner's words, the date, a link to where they are
  recorded, and whether it is guidance or a requirement. Only open questions take input.
- A revision opens with **What changed since your last look**: a short list of what moved,
  each linking to its section. The owner does not re-read a page to find the difference.

## 4. Every term links to its definition

- Each term of art, project term or piece of jargon is a link to where it is defined, best
  first: the owner's own words (the project's notes doc), the design doc section, the code (a public
  interface, pinned to a commit with a line anchor), the tool's or library's own docs.
- Each link carries a one-line meaning shown on hover and keyboard focus. On a phone the first
  tap shows the meaning and the second follows the link.
- A term with no home anywhere goes in the page's terms table (meaning, why it is needed),
  which is itself linked from the term.
- Before publishing, check that every linked page loads.

## 5. Short, with the depth folded away

- The visible page holds what the owner needs to decide or act, at about 600 words. Reference detail
  for reviewers (contracts, wire types, full requirement lists, plans) sits in one folded
  section.
- The 600 words is a guide, not a cap. When a cold read (§7) finds the page lacks context, add
  visible context, even past the length of the page it replaces (owner, 2026-11-30, answering
  "Yes, all three" to this wording among others; general guidance: "when a cold read fails
  because the page lacks context, a revision may grow past the page it replaces").
- A paragraph over three sentences becomes a table, a list or a diagram. Background is a visual
  before it is words; a flowchart reaches the owner as a rendered picture, never Mermaid source.
- Structure carries information: no labels above headings, no section numbers unless the
  order matters, no cards around every block.

## 6. A designer's pass before publishing

The `impeccable` skill (pbakaus/impeccable) is that designer, where it is installed. Before a
page goes to the owner:

1. Where installed, run its `distill`, `clarify` and `layout` passes on the page, and read its
   craft floor.
2. Where installed, run its detector over the file (`impeccable detect --json <file>`) and fix
   what it finds.
3. Check the page once at phone width and in both themes where the session can render it.

## 7. Read cold before it ships

The owner, 2026-11-30 (general guidance), on a design page he rejected: "i dont know how to
review this. you have not shown or explained any part of this proposal"; and "Every artifact
should be independently reviewed to ensure that it makes sense to someone reading it cold."

- **Every Artifact page is read cold before it is published,** by a reader who has seen none of
  the drafts and reads only what is visible (folded parts count as unread). The reader answers:
  1. the declared kind, and does the page do what that kind is for (a decision page asks 1-3
     questions, each labelled "general guidance" or "absolute requirement"; a review page says
     what to check and how to answer; briefing, report and knowledge pages ask nothing);
  2. what is proposed, or what happened;
  3. what changes for the reader, against the request the page quotes (decision, review and
     briefing pages quote the request they answer);
  4. can each question be answered from its visible line alone;
  5. does each diagram show what it claims (a diagram that only lists names fails);
  6. which words or names appear with no meaning nearby.
  The page passes when 1-5 hold and nothing in 6 blocks understanding. A failed read returns
  the smallest fixes, which may add visible context (§5).
- **Who reads it:** where the `page-check` plugin is installed, its hook runs this read on every
  page publish and blocks a page that fails or declares no kind; the plugin is off unless an
  install turns it on (owner, 2026-11-30, answering "Yes, all three"; general guidance).
  Elsewhere the author runs the same read with a fresh agent given only the page.
- **Screenshots:** put rendered screenshots of the page in a folder named `<page>.shots/` beside
  the page file (`gate.html.shots/` for `gate.html`), so the reader judges each diagram as drawn.
- **Two failed reads: stop.** Tell the owner in chat what is stuck; never publish past a failed
  read. An unattended run persists the page, notifies and ends (`workflow:orchestrator`).
- **Generated recurring reports** declare `<meta name="page-generator" content="<generator>">` and
  are read cold when the generator changes, not on every run (owner, 2026-11-30, answering "Yes,
  all three"; general guidance).

## Pre-publish checklist

- The kind fits the mapping in §0, and the page declares it (`page-kind`).
- The first screen alone tells the owner the kind, what is asked and in what role, or what
  happened.
- Every question's visible line states the whole question and what the answer changes; its
  fold-out holds only background, led by a visual; its comparison table has gives, costs and
  what you'd see.
- The owner's earlier answers are shown as answered, with the owner's words and their kind; a revision says what
  changed.
- Every term links to its definition and shows a one-line meaning; every link loads.
- The visible page is about 600 words, or longer where a cold read asked for context;
  reference detail is folded.
- Where impeccable is installed, its pass and detector ran, and their findings are fixed.
- A reader who saw no drafts read the page cold (§7) and it passed.
