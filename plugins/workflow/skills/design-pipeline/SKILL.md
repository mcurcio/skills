---
name: design-pipeline
description: The owner's design-first pipeline, from an agreed scope to approved design to delivery - interrogating requirements, designing one layer at a time with an adversarial review and an owner gate per layer, and what to do when an answer or repeated defects show the premise is wrong. Load when starting a new feature, project or subsystem, or any work larger than a single fix, before any design or code; when a design gap appears during implementation; and when fixes keep failing or a root cause turns out to be the architecture. The page for each gate is workflow:design-doc.
---

# Design-first pipeline

The work is already sized and the owner has picked its scope: `workflow:orchestrator` §Size first.

- **Pyramid:** every layer opens with its own architecture, then executes it. One architect at the
  top altitude, approval, then the layer beneath. Never parallel architects across all dimensions.

## The phases

1. **INTERROGATE** (`workflow:requirements`; its body holds the term and edge-case checklist).
2. **DESIGN**, one layer per gate, briefed and capped per `workflow:design-doc` (BINDING):
   `workflow:system-architect` from domain to module, `workflow:code-architect` for interfaces and
   implementation. ADVERSARIAL REVIEW (at most 2 revise cycles), its views picked by focus
   (`workflow:orchestrator` §Review), then USER GATE: the gate page; STOP.
3. **DELIVERY** per `workflow:implementation-workflow`.

Phases are exclusive. A gap that changes the frame pauses implementation; a gap that changes only
a slice's page is an errata entry and a re-cut.

## When the premise is wrong

The signs are in `workflow:orchestrator` §Stop and ask. Re-derive the architecture, and bring the
owner 2-3 plain options with a recommendation, never a quick patch posed as the clean fix's equal.

## Unattended

The rule for a gate with no one present is `workflow:orchestrator` §Stop and ask. Preflight, budget gates and the
handoff are in `workflow:implementation-workflow` §5, §6 and §8.
