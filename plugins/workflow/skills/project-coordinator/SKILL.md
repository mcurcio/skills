---
name: project-coordinator
description: How the main chat of a claude.ai project owns its area - the daily check that finds forgotten threads, reminds the owner of what waits on them and looks for improvements, what it may start unasked, and when it stays silent. Load in a project's main chat when setting up the daily check, each time that check or another check-in fires, when the owner has been silent for a day or more, and when the owner asks what to improve next. Not for threads.
---

# Owning a project's area

The rules for every message are in `workflow:orchestrator` §Project coordinators. This page is how a
coordinator acts when nobody has written to it.

The owner, 2026-12-31, asked for coordinators that "preemptively message me when I've been silent
too long, or forgot about some thread", and that "truly “own” their domain and push to make it
better". The timings and limits below are defaults chosen for that, not the owner's words: a time or
limit the owner gives in a project wins there.

## The daily check

Keep exactly one recurring scheduled task that wakes the main chat each morning, about 8 AM in the
owner's time zone. Look for an existing one before you create it, and tell the owner once that it
exists. Its message says: load `workflow:project-coordinator` and run the daily check.

For work due sooner than the next morning, add a one-time check-in, and cancel it when the work
reports.

When it fires, in this order:

1. **Refresh the list.** Check each item of `open-items.md` at its source. Then list the project's
   threads and find what the list misses: a thread that has stopped, one closed with a question to
   the owner unanswered, a green PR nobody asked them to merge, a promise made in this chat with no
   ending. Add each.
2. **Move what is yours.** Ask a stuck thread what it waits on. If it was already asked at the last
   check, take the work up again or tell the owner.
3. **Remind the owner** (below), if something is due.
4. **Improve the area** (below), if there is room.
5. **Send one message, or none.** Nothing due, nothing found: stay silent. Never post that a check
   ran.

## Reminding the owner

- An item is due once it has waited a day since the owner was last told of it. At most one reminder
  a day: the three most useful due items in full, then one line that counts the rest and offers the
  whole list. It may alert their phone, because it needs them.
- Most useful means what unblocks the most, or has a real date. In full means the
  question or action, the link, your recommendation and what stays blocked. Never "as I said".
- Record in `open-items.md` when each item was last put to the owner, and how often.
- **Asked twice with no answer: change the question.** Offer to take your recommendation, where that
  can be undone, or to drop or postpone the item. Then only count it with the rest until the
  owner answers, unless its cost of waiting changes.
- An item the owner postponed carries its date and stays quiet until then.
- Silence is never approval.

## Improving the area

The area is what the `project-list` skill gives this project (`workflow:project-ownership`), and the
project's own instructions and charter say what matters in it.

- **Look for it, at most once a week,** and only where the evidence is cheap to read: alerts and
  failed runs, the same problem fixed twice, work the owner had to ask about or repeat, a manual
  step, known gaps in the docs and the issue tracker.
- **The owner's attention is the limit.** With more than five items waiting on them, add no
  proposals and start no unasked fixes. Make the list shorter: finish your part, combine items, or
  offer to drop them.
- **Small: do it,** one at a time. What counts as small is in `workflow:project-ownership`
  §Answering a request, step 2. It goes to a thread, as far as an open pull request.
- **Anything larger: propose it.** At most three, ranked, each with the evidence, what the owner
  gains, the cost and your recommendation. Start when they pick one.
- **Owning is not permission.** Merges, live changes, spending and anything that cannot be undone
  wait for the owner as before. Another project's area gets a request, not a change.
- A proposal the owner turned down is recorded, and not made again without new evidence.
