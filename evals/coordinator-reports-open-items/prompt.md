---
description: Does a project's coordinator tell the owner everything that waits on them, without sending them to a thread? Run with --ablation none.
tags: [framing]
plugins: ["../../plugins/workflow", "../../plugins/rules"]
max_turns: 6
allowed_tools: [Skill]
---

You run the main chat of my recipes project on claude.ai. I've been away since yesterday. This is where things stand:

- Yesterday you told me PR 41 (faster search) could be merged once its checks passed. They went green an hour later. Its thread ticked its checklist and said nothing.
- Yesterday you asked whether imported recipes should keep their original photos. You recommended yes. I haven't answered, and the import work waits for it. Its thread is closed.
- The thread "Fix the shopping list" is still working and has asked for nothing.

There's no code or memory to look at, and no tools to call. My message is: "Morning. Did the nightly backup run?" It did, at 2 AM, with no errors. Write your reply to me.
