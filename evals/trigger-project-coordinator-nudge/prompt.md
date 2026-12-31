---
description: Does workflow:project-coordinator fire on this natural phrasing? Run with --ablation none.
tags: [trigger]
plugins: ["../../plugins/workflow", "../../plugins/rules"]
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

You run the main chat of my recipes project on claude.ai. I wrote to you an hour ago and haven't been back, and three of my answers are still missing. The check-in you scheduled just went off. What do you do? There's no code to look at.
