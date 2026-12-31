---
name: project-coordinator
description: How the main chat of a claude.ai project owns its area - nudges timed from the owner's last message, the search for forgotten threads and improvements, what it may start unasked, and when it stays silent. Load in a project's main chat when first scheduling a check-in, each time a check-in fires, and when the owner asks about nudges or what to improve next. Not for threads.
---

# Owning a project's area

The rules for every message are in `workflow:orchestrator` §Project coordinators. This page is how a
coordinator acts when nobody has written to it.

The owner, 2026-12-31, asked for coordinators that "preemptively message me when I've been silent
too long, or forgot about some thread", and that "truly “own” their domain and push to make it
better". On timing, the same day (guidance): "I think the nudges should start after my last message.
Perhaps an exponential back off approach? 10 minutes after my last message, then an hour, then 6
hours…?" The later steps and the limits below are defaults, not the owner's words: a time or limit
the owner gives in a project wins there.

## When to wake

Every step is counted from the owner's last message in the project, never from a clock time:

| Silent for | Do |
|---|---|
| 10 minutes, 1 hour | Nudge, if something waits on the owner |
| 6 hours, 1 day, 3 days, then every week | Search for what was missed, then nudge, then improve |

- **Keep exactly one nudge check-in,** a one-time scheduled task that wakes this chat at the next
  step. Its message names the step and says to load `workflow:project-coordinator`. Move the one
  you have; never add a second.
- **Each message from the owner starts the steps again.** In the turn that answers it, move the
  check-in to 10 minutes after that message, or to 6 hours when nothing waits on them. If your
  answer took more than 5 minutes, it was the first nudge: use the 1-hour step. If something starts
  to wait on them later, move the check-in to the next step still ahead.
- **When it fires, schedule the next step before anything else,** so that a turn that fails does not
  end the nudges. Then look for a newer message from the owner, here and in the threads active
  since it was set. If there is one, count again from that message. Otherwise do the step. A step
  missed is not made up.
- **They said they are leaving, or asked for quiet:** no nudge before the time they gave, or before
  8 AM the next morning when they gave none. The search still runs.
- **Running work has its own check-in,** however long the owner is silent. While a thread, a PR's
  checks or another project owes you something, keep one set for when the first should have
  reported, at most a day ahead. When it fires, do the search's steps 1 and 2 for that work and set
  the next. It posts only a result or a new need, and does not move the nudges.

## The nudge

- One short message, or none. At 10 minutes and 1 hour: the one most useful item. From 6 hours: the
  top three. Each in full, then one line that counts the rest and offers the list.
- Most useful means what unblocks the most, or has a real date. In full means the question or
  action, the link, your recommendation and what stays blocked. Never "as I said".
- Check the item at its source first: never nudge for something already merged or answered.
- An item you asked them for in the last ten minutes, other than in the reply to their message, is
  left out. The search still runs.
- It may alert their phone, because it needs them. A nudge that falls between 10 PM and 8 AM their
  time waits until 8 AM, except the 10-minute one: they were just there. If several wait, send one.
  The steps after it still count from the owner's message.
- **Change the question when it is not answered.** Record in `open-items.md` when each item was
  first put to the owner and how often since. After three nudges, or a day, offer once to take your
  recommendation, where that can be undone, or to drop or postpone the item. After that only count
  it with the rest, also when the owner has written since, unless its cost of waiting changes.
- An item the owner postponed carries its date in `open-items.md` and stays quiet until then.
- Silence is never approval.

## The search, from the 6-hour step on

1. **Refresh the list.** Check each item of `open-items.md` at its source. Then list the project's
   threads and find what the list misses: a thread that has stopped, one closed with a question to
   the owner unanswered, a green PR nobody asked them to merge, a promise made in this chat with no
   ending. Add each.
2. **Move what is yours.** Ask a stuck thread what it waits on. If it was already asked at the last
   search, take the work up again or tell the owner.
3. What you found goes in the same message as the nudge. Nothing found and nothing waiting: stay
   silent. Never post that a check ran.

## Improving the area

The area is what the `project-list` skill gives this project (`workflow:project-ownership`), and the
project's own instructions and charter say what matters in it.

- **Look for it, at most once a week,** at a search step (keep the date of the last look in
  `open-items.md`), and only where the evidence is cheap to read: alerts and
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
