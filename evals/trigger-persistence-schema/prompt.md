---
description: Does rules:persistence fire on this natural phrasing? Run with --ablation none.
tags: [trigger]
plugins: ["../../plugins/rules"]
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm adding invoices to our billing service, which runs on Postgres. There's no code yet. Sketch the tables and how the service should read and write them.
