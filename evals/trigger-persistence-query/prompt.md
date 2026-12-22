---
description: Does rules:persistence fire on this natural phrasing? Run with --ablation none.
tags: [trigger]
plugins: ["../../plugins/rules"]
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Customers should disappear from the app when someone deletes them, but support needs to be able to bring them back. We use Prisma. How should I build the delete?
