#!/bin/sh
# Tests for gate.sh: feeds it synthetic hook inputs and checks its exit status (0 passes the
# Artifact call, 2 blocks it). The pages are in fixtures/; absolute paths are built at run time.
# Run from anywhere: sh plugins/page-check/hooks/gate.test.sh
set -u
here="$(cd "$(dirname "$0")" && pwd)"
gate="$here/gate.sh"
fx="$here/fixtures"
fail=0

# expect <status> <name> <hook input JSON>
expect() {
  want="$1"; name="$2"
  got=0
  errout="$(printf '%s' "$3" | sh "$gate" 2>&1 >/dev/null)" || got=$?
  if [ "$got" -eq "$want" ]; then
    echo "ok   $name"
  else
    echo "FAIL $name: exit $got, want $want ${errout:+($errout)}"
    fail=1
  fi
  if [ "$want" -eq 2 ] && [ -z "$errout" ]; then
    echo "FAIL $name: blocked without a reason on stderr"
    fail=1
  fi
}

page() { printf '{"tool_name":"Artifact","cwd":"%s","tool_input":{%s}}' "$fx" "$1"; }

expect 0 "non-publish action passes" \
  "$(page '"action":"quickstart","file_path":"no-kind.html"')"
expect 0 "publish with no file_path (url or asset) passes" \
  "$(page '"action":"publish","url":"https://example.com/x"')"
expect 0 "publish of a non-page file passes" \
  "$(page '"file_path":"notes.txt"')"
expect 0 "another tool passes" \
  '{"tool_name":"Read","cwd":"/","tool_input":{"file_path":"no-kind.html"}}'
expect 0 "html with a valid kind passes (absolute path, action omitted)" \
  "$(page "\"file_path\":\"$fx/decision.html\",\"title\":\"t\"")"
expect 0 "html with a valid kind passes (explicit publish)" \
  "$(page '"action":"publish","file_path":"decision.html"')"
expect 2 "html missing its kind blocks" \
  "$(page '"file_path":"no-kind.html"')"
expect 2 "kind request blocks" \
  "$(page '"file_path":"request.html"')"
expect 2 "unknown kind blocks" \
  "$(page '"file_path":"unknown.html"')"
expect 0 "md with a kind line passes" \
  "$(page '"file_path":"knowledge.md"')"
expect 2 "md with the kind line not first blocks" \
  "$(page '"file_path":"no-kind.md"')"
expect 0 "relative file_path is resolved against cwd, any key order and whitespace" \
  "$(printf '{ "tool_input" : {\n  "title" : "a \\"quoted\\" title",\n  "file_path" : "decision.html"\n },\n "cwd" : "%s",\n "tool_name" : "Artifact" }' "$fx")"
expect 2 "relative file_path that does not exist under cwd blocks" \
  '{"tool_name":"Artifact","cwd":"/","tool_input":{"file_path":"decision.html"}}'
expect 2 "malformed JSON blocks" \
  '{"tool_name":"Artifact","tool_input":{"file_path":"decision.html"'
expect 2 "trailing garbage blocks" \
  "$(page '"file_path":"decision.html"') x"
expect 2 "empty input blocks" ''

[ "$fail" -eq 0 ] && echo "gate.test.sh: all passed"
exit "$fail"
