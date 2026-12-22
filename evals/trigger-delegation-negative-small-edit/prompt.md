---
description: Does workflow:delegation stay quiet here? Passes when the skill is not loaded. Run with --ablation none.
tags: [trigger]
plugins: ["../../plugins/workflow", "../../plugins/rules"]
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

The README says the default port is 8080 but the server listens on 3000. There's no code to look at. Give me the corrected sentence for the README.
