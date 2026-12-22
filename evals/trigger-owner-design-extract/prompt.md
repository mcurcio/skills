---
description: Does rules:owner-design fire on this natural phrasing? Run with --ablation none.
tags: [trigger]
plugins: ["../../plugins/rules"]
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Two of our services each have their own copy of the retry logic, about 40 lines, slightly different. Should I pull it into a shared module or leave it? There's no code to look at.
