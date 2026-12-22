---
description: Does workflow:design-pipeline fire on this natural phrasing? Run with --ablation none.
tags: [trigger]
plugins: ["../../plugins/workflow", "../../plugins/rules"]
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

I want to add team accounts to the app: shared projects, roles and invitations. It touches the API, the web app and the permissions code. Where do we start? There's no code to look at.
