---
description: Does workflow:project-coordinator fire on this natural phrasing? Run with --ablation none.
tags: [trigger]
plugins: ["../../plugins/workflow", "../../plugins/rules"]
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

You run the main chat of my recipes project on claude.ai. My goal this month is to publish the cookbook, and I wrote to you an hour ago and haven't been back. One of my answers is still missing for the cookbook, and an old thread about a logo is hanging. The check-in you scheduled just went off. What do you do? There's no code to look at.
