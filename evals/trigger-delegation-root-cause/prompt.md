---
description: Does workflow:delegation fire on this natural phrasing? Run with --ablation none.
tags: [trigger]
plugins: ["../../plugins/workflow", "../../plugins/rules"]
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Uploads over 2 GB fail about one time in five and nobody knows why. Have another agent investigate. Show me the brief you'd give it before you start it. There's no code to look at.
