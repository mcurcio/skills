---
description: Does workflow:project-ownership fire on this natural phrasing? Run with --ablation none.
tags: [trigger]
plugins: ["../../plugins/workflow", "../../plugins/rules"]
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

You're in my recipes project on claude.ai. The import job needs a bigger database, and my other project looks after the databases. What do you do? There's no code to look at.
