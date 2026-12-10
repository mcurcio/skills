#!/usr/bin/env bash
# The repo's checks, run by CI on every pull request and runnable locally from the repo root:
#   1. Claude Code's validator on the marketplace and each plugin. Its only tolerated warning is
#      the missing "version": the version lives in the git tag, never in a file (README).
#   2. Every skill and agent opens with frontmatter giving a name and a description (the
#      validator does not check this).
#   3. Each file a SessionStart hook injects stays under 9,500 characters: hook output over
#      10,000 arrives cut to a short preview that Claude is not told to read past.
#   4. The plugins' copies of hooks/inject.sh are identical (one script, copied because a
#      plugin cannot read another plugin's files).
#   5. Nothing private: no local home paths, mounted volumes, email addresses or secret refs.
#   6. The page-check plugin's gate (hooks/gate.sh) passes its tests on synthetic pages.
#   7. The principle catalog (rules:owner-design) holds together:
#      - each "### " entry has non-empty Builder's question, Challenger's test and Applies-at
#        lines, and no field twice; no two entries share a name; Applies at names one layer of
#        the design ladder, or "<first> to <last>" in order;
#      - an entry has a Rule line exactly when it is not a bold rule of rules:global §Design
#        philosophy; every top-level bullet there starts with a bold name, and each has an entry;
#      - every owner-design § citation in a .md file under plugins/, backticked or not, starts
#        with an entry's name, as does every bare § cross-reference inside the catalog.
set -u
cd "$(dirname "$0")/.."
claude="${CLAUDE:-claude}"
fail=0
err() { echo "FAIL: $*"; fail=1; }

for target in . plugins/*/; do
  out="$("$claude" plugin validate --json "$target")"
  rc=$?
  [ "$rc" -eq 0 ] || err "claude plugin validate $target exited $rc"
  printf '%s' "$out" | node -e '
    let s = ""; process.stdin.on("data", d => s += d).on("end", () => {
      const r = JSON.parse(s), bad = [];
      const walk = v => { if (Array.isArray(v)) v.forEach(walk); else if (v && typeof v === "object") {
        for (const w of v.warnings || []) if (!/(^|[ .])version$/.test(w.path || "")) bad.push(`warning ${w.path}: ${w.message}`);
        for (const e of v.errors || []) bad.push(`error ${e.path}: ${e.message}`);
        Object.values(v).forEach(walk); } };
      walk(r); if (bad.length) { console.log(bad.join("\n")); process.exit(1); } });' \
    || err "validator findings for $target"
done

while IFS= read -r f; do
  head -1 "$f" | grep -qx -- '---' || { err "$f: no frontmatter"; continue; }
  fm="$(awk 'NR > 1 && $0 == "---" { exit } NR > 1' "$f")"
  printf '%s\n' "$fm" | grep -q '^name: [a-z0-9-]\{1,\}$' || err "$f: frontmatter has no valid name"
  printf '%s\n' "$fm" | grep -q '^description: .' || err "$f: frontmatter has no description"
done < <(find plugins -path '*/skills/*/SKILL.md' -o -path '*/agents/*.md')

for hooks in plugins/*/hooks/hooks.json; do
  plugin="$(dirname "$(dirname "$hooks")")"
  for skill in $(grep -o 'inject\.sh\\" [a-z0-9-]*' "$hooks" | awk '{ print $2 }'); do
    n="$(CLAUDE_PLUGIN_ROOT="$plugin" sh "$plugin/hooks/inject.sh" "$skill" | wc -m | tr -d ' ')"
    [ "$n" -gt 0 ] || err "$plugin injects $skill, which printed nothing"
    [ "$n" -lt 9500 ] || err "$plugin/skills/$skill/SKILL.md injects $n characters (limit 9,500)"
  done
done

first=""
for s in plugins/*/hooks/inject.sh; do
  [ -z "$first" ] && first="$s" && continue
  cmp -s "$first" "$s" || err "$s differs from $first"
done

if grep -rnIE '/Users/|/Volumes/|/home/[a-z]|op://|[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}' \
     --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=.work \
     --exclude=package-lock.json --exclude=CHANGELOG.md --exclude=check.sh . \
   | grep -vE 'noreply@anthropic\.com|@semantic-release/|@anthropic-ai/'; then
  err "private-looking text above"
fi

sh plugins/page-check/hooks/gate.test.sh || err "page-check gate tests"

find plugins -name '*.md' | node -e '
  const fs = require("fs"), read = f => fs.readFileSync(f, "utf8"), bad = [];
  const layers = ["domain", "system", "service", "module", "interfaces", "implementation"];
  const parts = read("plugins/rules/skills/owner-design/SKILL.md").split(/^### /m).slice(1);
  const names = parts.map(p => p.split("\n")[0].trim());
  names.forEach((n, i) => { if (names.indexOf(n) !== i) bad.push(`entry "${n}" appears twice`); });
  const resolves = c => names.some(n => c.startsWith(n) && !/^[\w\x27-]/.test(c.slice(n.length)));
  const cite = /§ ?(?!<)(?=([^`§]{0,80}))/g;
  const g = read("plugins/rules/skills/global/SKILL.md").split(/^## Design philosophy$/m)[1].split(/^## /m)[0];
  const rules = [];
  for (const l of g.split("\n").filter(l => /^- /.test(l))) {
    const m = l.match(/^- \*\*(.+?)[:.]?\*\*/);
    if (m) rules.push(m[1]); else bad.push(`rules:global Design philosophy bullet with no bold name: ${l.slice(0, 50)}`);
  }
  for (const r of rules) if (!names.includes(r)) bad.push(`rules:global rule "${r}" has no catalog entry`);
  parts.forEach((p, i) => {
    const body = p.split(/^## /m)[0], e = `entry "${names[i]}"`;
    for (const f of ["Rule", "Why", "Builder\x27s question", "Challenger\x27s test", "Applies at"])
      if ((body.match(new RegExp(`^- \\*\\*${f}:\\*\\*`, "gm")) || []).length > 1) bad.push(`${e} has more than one ${f} line`);
    for (const f of ["Builder\x27s question", "Challenger\x27s test", "Applies at"])
      if (!new RegExp(`^- \\*\\*${f}:\\*\\* +\\S`, "m").test(body)) bad.push(`${e} has no non-empty ${f} line`);
    const ruled = /^- \*\*Rule:\*\* +\S/m.test(body), inGlobal = rules.includes(names[i]);
    if (ruled === inGlobal) bad.push(inGlobal ? `${e} restates its rules:global rule in a Rule line`
                                              : `${e} has no Rule line and is no rules:global rule`);
    const at = body.match(/^- \*\*Applies at:\*\* +(\S+)(?: to (\S+))? *$/m);
    if (at) { const a = layers.indexOf(at[1]), z = at[2] ? layers.indexOf(at[2]) : a;
      if (a < 0 || z < 0 || z < a || (at[2] && z === a)) bad.push(`${e} applies at a bad range: ${at[0].slice(17)}`); }
    else bad.push(`${e} has no Applies at "<layer>" or "<first> to <last>"`);
  });
  const catalog = read("plugins/rules/skills/owner-design/SKILL.md").replace(/\s+/g, " ");
  for (const m of catalog.matchAll(cite))
    if (!/`[a-z-]+:[a-z-]+` ?$/.test(catalog.slice(0, m.index)) && !resolves(m[1]))
      bad.push(`owner-design: cross-reference §${m[1].slice(0, 40)}... names no catalog entry`);
  let s = ""; process.stdin.on("data", d => s += d).on("end", () => {
    for (const f of s.split("\n").filter(Boolean)) {
      const t = read(f).replace(/\s+/g, " ");
      for (const m of t.matchAll(cite))
        if (/owner-design[`\x27" ]{0,4}$/.test(t.slice(Math.max(0, m.index - 20), m.index)) && !resolves(m[1]))
          bad.push(`${f}: citation §${m[1].slice(0, 40)}... names no catalog entry`);
    }
    if (bad.length) { console.log(bad.join("\n")); process.exit(1); } });' \
  || err "principle catalog findings above"

[ "$fail" -eq 0 ] && echo "RESULT=PASS"
exit "$fail"
