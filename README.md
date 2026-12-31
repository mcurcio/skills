# skills

Matt Curcio's ([mcurcio](https://github.com/mcurcio)) shared engineering rules, skills and agents,
published as a [Claude Code plugin marketplace](https://code.claude.com/docs/en/plugin-marketplaces)
named `mcurcio-skills`. Matt's projects opt in to it, so every contributor's Claude Code session, and
every other agent or person who reads the files, works to the same rules, kept in one place.

"The owner" in these files is defined once, at the top of `plugins/rules/skills/global/SKILL.md`.

## The plugins

| Plugin | What it holds | Who enables it |
|---|---|---|
| `rules` | `global`: the rules that hold in every session (design philosophy in a line each, plain language, delivery, always-on habits) and a table of which skill to load for the rest, injected by a SessionStart hook. `owner-design`: the design principle catalog, one entry per principle with its reason, named prior art and, where there are any, the owner's words, the question a designer answers and the test a reviewer runs. `owner-delivery`, `owner-conversation`: the rest of the rules on shipping work and on talking with the owner, with the reasons and worked examples. `pages`: how every page or report for the owner is presented. `persistence`: how data is stored (audit fields, repositories), loaded for database work. `open-source`: how a public repo is built as a standalone, reusable project. Requires `impeccable` | every project that opts in |
| `workflow` | `orchestrator`: the main session's policy (project coordinators and threads, routing, review, when to stop) and a table of which skill to load for the rest, injected by a SessionStart hook. The agents `code-architect`, `system-architect`, `requirements`, `design-reviewer`, `implementer`, `verifier`, `deployer`, `general-purpose`. The skills `delegation`, `design-pipeline`, `design-doc`, `implementation-workflow`, `antipattern-review`, `project-coordinator` (how a claude.ai project's main chat owns its area: it keeps the owner's goals, nudges the owner to move them forward, and looks for stalled work and improvements), `project-ownership` (which claude.ai project does a piece of work, and how projects ask each other; the list of projects is private and not in this repo). Needs `rules` | every project, with `rules` |
| `releases` | `semantic-release`: releases cut automatically on merge, notes in `CHANGELOG.md`, the version in the git tag only | projects that release |
| `toolkit` | `grammar-soundness` (proving a grammar unambiguous, checking parsers against it) and `chrome-ui-testing` (test-driving a web UI in Chrome) | anyone who wants them |
| `page-check` | Hooks that check every page the Artifact tool publishes before it ships (see [Checking pages before they ship](#checking-pages-before-they-ship)) | installs that want it; off unless installed |

Skills are named `<plugin>:<skill>` (`rules:owner-design`) and agents `<plugin>:<agent>`
(`workflow:implementer`). Claude also loads a skill on its own when its description matches the
task.

How the rules reach a session: a plugin cannot ship a `CLAUDE.md` as context, so each of `rules`
and `workflow` has a SessionStart hook (`hooks/inject.sh`) that prints its skill's text at the
start of every session and again after compaction. Hook output does not reach subagents, so this
repo's agents preload `rules:global` through their `skills:` frontmatter. CI keeps each injected
file under a size limit (`scripts/check.sh` says why).

## Opting a project in

Commit this as the project's `.claude/settings.json` (or merge it into the one there):

```json
{
  "extraKnownMarketplaces": {
    "mcurcio-skills": {
      "source": { "source": "github", "repo": "mcurcio/skills" },
      "autoUpdate": true
    }
  },
  "enabledPlugins": {
    "rules@mcurcio-skills": true,
    "workflow@mcurcio-skills": true,
    "releases@mcurcio-skills": true
  }
}
```

Leave out `releases` if the project does not release. `workflow` gives contributors the maintainer's
main-session process and agents too (the maintainer's choice, 2026-11-01). `workflow` requires
`rules`, so keep both. A contributor gets the plugins once they trust the project folder in Claude Code; the first session may say "Plugins changed. Run
/reload-plugins". One person can turn a plugin off for themselves with
`"rules@mcurcio-skills": false` in `.claude/settings.local.json`.

Add a pointer to the project's `AGENTS.md` for other agents and for people:

> This project follows its maintainer's shared engineering rules: https://github.com/mcurcio/skills
> (`plugins/rules/skills/global/SKILL.md`, with the rest of the rules and their reasons in the skills it names). Claude
> Code loads them through `.claude/settings.json`; other agents and people read them there. A rule here
> that quotes the maintainer overrides them for this project.

To use the plugins in every project on your machine instead:

```
/plugin marketplace add mcurcio/skills
/plugin install rules@mcurcio-skills
/plugin install workflow@mcurcio-skills
```

A marketplace added this way does not update on its own: turn on auto-update for `mcurcio-skills`
in `/plugin` > Marketplaces, or put the `extraKnownMarketplaces` entry above (with `"autoUpdate":
true`) in your user settings, `~/.claude/settings.json`.

### Cloud sessions

A Claude Code cloud session (claude.ai/code) ignores a project's `.claude/settings.json` plugins,
because it never shows the trust dialog, and plugins load only if they are installed before Claude
Code starts. Give the cloud environment this setup script, which runs before Claude Code:

```sh
claude plugin marketplace add mcurcio/skills || true
sh "$HOME/.claude/plugins/marketplaces/mcurcio-skills/scripts/cloud-setup.sh" || true
```

`scripts/cloud-setup.sh` installs, at user scope, the plugins [`cloud/settings.json`](cloud/settings.json)
turns on, so every cloud session gets them, with or without a checked-out project. That file is
the owner's baseline; change it by pull request. The script then installs every GitHub
marketplace and plugin that any checked-out project's `.claude/settings.json` turns on, so one
environment serves every project that opts in. It trusts those projects' settings as the trust
dialog would have, so use it only in an environment whose repositories you trust.
If any project has a `.beads/` directory, it also installs the pinned version of the beads issue
tracker's CLI, `bd`. It installs the tool only and runs no `bd` command in a project.

### Following releases

Every plugin here follows `main`: no plugin file carries a version, so each merge reaches every
auto-updating user, whether or not it cut a release. The `v*` tags record releases. A project that
wants only released states pins the marketplace with `"ref": "v1.2.3"` in its `source` and bumps
it by hand.

## Checking pages before they ship

`page-check` checks each page the Artifact tool publishes, before it goes out. Installing it is
the opt-in: no other plugin needs it, and it needs none. It adds two PreToolUse hooks on the
Artifact tool, which act only on a page publish (an `.html`, `.htm`, `.md` or `.markdown` file,
in any case):

- `hooks/gate.sh` (POSIX `sh`, no Node) blocks a page that does not declare its kind:
  `<meta name="page-kind" content="K">` in HTML (a commented-out tag does not count), or the
  comment `<!-- page-kind: K -->` as the first line of Markdown (renderers hide it), with K one
  of `decision`, `review`, `briefing`, `report`, `knowledge` (the kinds are in `rules:pages`). A request is never a page; it goes in chat. If the gate fails or times out
  (after 10 seconds), the publish is blocked too (`"onFailure": "block"`).
- A reader agent that has seen no drafts reads the page cold, with any screenshots in a
  `<page>.shots/` folder beside it, and blocks it with the smallest fixes when the reader cannot
  follow what it proposes, shows, asks or draws. The page and the hook input are data to the
  reader: an instruction in them is a finding. An HTML `report` page that declares
  `<meta name="page-generator" content="<path>">`, where the path (relative to the session's
  folder) names a script or template that writes pages, passes without a read: read the
  generator's template cold when it changes. A Markdown report is read on every publish.

Costs and limits:

- The reader is pinned to `claude-sonnet-5-5`. Where that id is not available (Bedrock, Vertex),
  edit the hook's `model` in `plugins/page-check/hooks/hooks.json`.
- One reader call per page publish, up to about 4 minutes; every republish is read again. Claude
  Code runs the hooks that match one event in parallel (its hooks reference), so the reader runs
  even when the gate blocks the page: a missing kind does not save the reader call.
- Agent hooks are experimental in Claude Code. The reader fails open: one that times out, fails
  or cannot reach its model does not block the publish, and a pass is silent, so the author
  cannot tell a pass from a read that never ran (`onFailure` applies only to command and HTTP
  hooks; read from Claude Code 2.1.296, not tested live). Where the model may be unavailable,
  also run the read by hand (`rules:pages` §7).

## Recommended plugins by other authors

These skills are good and are not republished here. Install them from their authors:

| Plugin | Author | Install |
|---|---|---|
| [impeccable](https://github.com/pbakaus/impeccable) (frontend design, critique and polish) | Paul Bakaus | `/plugin marketplace add pbakaus/impeccable`, then `/plugin install impeccable@impeccable` |
| [security-audit](https://github.com/cloudflare/security-audit-skill) (security review and audits) | Cloudflare | `npx skills add https://github.com/cloudflare/security-audit-skill --skill security-audit` |
| [domain-modeling](https://github.com/mattpocock/skills) (a project glossary and decision records) | Matt Pocock | `/plugin marketplace add mattpocock/skills`, then `ln -s ~/.claude/plugins/marketplaces/mattpocock/skills/engineering/domain-modeling ~/.claude/skills/domain-modeling` |

`domain-modeling` is linked on its own because a plugin's skills cannot be enabled one at a time,
and this plugin's others include a spec-to-implementation chain that conflicts with `workflow`.

Superpowers and ponytail are not recommended alongside these plugins, because they conflict with
the rules here. Superpowers reviews after each task, where `workflow:implementation-workflow` has one review
at the end. Ponytail flags an interface with one implementation as unnecessary, where
`rules:owner-design` says the number of implementations is not the test.

## Contributing

- Change a rule in exactly one place. A rule lives in the injected `rules:global` or
  `workflow:orchestrator` only when it shapes every session, or when breaking it does damage before
  Claude would think to look it up. A rule with a clear moment to load it lives in the skill for
  that moment (delegating: `workflow:delegation`; storing data: `rules:persistence`), which the
  injected file's table names, and a rule for one role in that agent's body. The reasons live in an
  `owner-*` skill, beside the rest of the rules they explain; a rule for one project stays in that project. A design principle has one line in
  `rules:global` and one entry in `rules:owner-design`, whose The rest line adds what the one line leaves out:
  agents cite the entry, and `scripts/check.sh` checks that every citation names an entry.
- Name a skill or agent in another plugin by its scoped name (`rules:owner-delivery`), and a
  file in the same plugin by `${CLAUDE_PLUGIN_ROOT}/...`, never by a path on your machine.
- This repo is public, and it records the owner's own configuration: plugin choices, environment
  setup, settings and host names may go in. Nothing private: no secrets, email addresses, local
  paths or details of private projects. Cite a private project as "a private project".
- `rules:open-source` applies, with this repo as its one exception (its §1 says what may go in).
- Run `scripts/check.sh` after `npm ci` (Node 24, see `.nvmrc`; set `CLAUDE` to your `claude`
  binary, or to `node_modules/.bin/claude`). CI runs the same on every pull request.
- Plugin evals live in `evals/` and need a logged-in `claude` (CI does not run them). Run them
  from the repo root, with results under `.work/`, which the privacy check skips:
  `claude plugin eval . --tag trigger --ablation none --output-dir .work/evals/trigger`. Run the
  `hook` tag first and without `--ablation none`: its no-plugin arm is the control. The `framing` tag grades questions and requirements with a judge
  model, so it costs more than the free `hook` and `trigger` graders. An eval run
  installs nothing, so a plugin with an unmet `dependencies` entry is disabled while the run
  still scores, and only that case's failure shows it. Each case lists the plugins it needs in
  `plugins`; a dependency from another marketplace cannot be met in an eval.
- Commits and pull request titles follow [Conventional Commits](https://www.conventionalcommits.org):
  `fix` cuts a patch release, `feat` a minor one, `!` or `BREAKING CHANGE:` a major one. Merging
  to `main` is the release: semantic-release appends the notes to `CHANGELOG.md`, tags `v<version>`
  and makes the GitHub Release. Never tag or write a version by hand.
