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
expect 0 "md with a first-line page-kind comment passes" \
  "$(page '"file_path":"knowledge.md"')"
expect 2 "md with the kind comment not first blocks" \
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

# Scope: the extension check ignores case and covers .htm and .markdown; a trailing space in the
# path is not a way around it. These pages live in a scratch folder made at run time.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
printf '<p>no kind</p>\n' > "$tmp/A.HTML"
printf '<p>no kind</p>\n' > "$tmp/a.htm"
printf '# no kind\n' > "$tmp/B.MD"
printf '# no kind\n' > "$tmp/a.markdown"
printf '<p>no kind</p>\n' > "$tmp/c.html "
for f in A.HTML a.htm B.MD a.markdown 'c.html '; do
  expect 2 "page scope: \"$f\" without a kind blocks" \
    "$(printf '{"tool_name":"Artifact","cwd":"%s","tool_input":{"file_path":"%s"}}' "$tmp" "$f")"
done
expect 2 "page scope: a trailing space after a page that does not exist blocks" \
  "$(page '"file_path":"decision.html "')"
printf '<meta name="page-kind" content="report">\n' > "$tmp/D.HTM"
expect 0 "page scope: an upper-case .HTM page with a kind passes" \
  "$(printf '{"tool_name":"Artifact","cwd":"%s","tool_input":{"file_path":"D.HTM"}}' "$tmp")"

# Non-ASCII: a page name in UTF-8, written literally or as a \u escape, reaches the right file.
printf '<meta name="page-kind" content="briefing">\n' > "$tmp/é.html"
for loc in C en_US.UTF-8 C.UTF-8; do
  got=0; LC_ALL="$loc" sh "$gate" >/dev/null 2>&1 <<EOF2 || got=$?
{"tool_name":"Artifact","cwd":"$tmp","tool_input":{"file_path":"é.html"}}
EOF2
  if [ "$got" -eq 0 ]; then echo "ok   literal UTF-8 page name passes (LC_ALL=$loc)"
  else echo "FAIL literal UTF-8 page name passes (LC_ALL=$loc): exit $got"; fail=1; fi
done
expect 0 "a \\u escaped page name passes" \
  "$(printf '{"tool_name":"Artifact","cwd":"%s","tool_input":{"file_path":"\\u00e9.html"}}' "$tmp")"
printf '<meta name="page-kind" content="report">\n' > "$tmp/$(printf '\360\237\230\200').html"
expect 0 "a surrogate-pair escaped page name passes" \
  "$(printf '{"tool_name":"Artifact","cwd":"%s","tool_input":{"file_path":"\\ud83d\\ude00.html"}}' "$tmp")"

# A page-kind meta inside an HTML comment declares nothing.
printf '<!-- <meta name="page-kind" content="decision"> -->\n<p>x</p>\n' > "$tmp/commented.html"
expect 2 "a page-kind meta inside an HTML comment blocks" \
  "$(printf '{"tool_name":"Artifact","cwd":"%s","tool_input":{"file_path":"commented.html"}}' "$tmp")"
printf '<!--\n<meta name="page-kind" content="decision">\n-->\n' > "$tmp/commented2.html"
expect 2 "a page-kind meta inside a multi-line HTML comment blocks" \
  "$(printf '{"tool_name":"Artifact","cwd":"%s","tool_input":{"file_path":"commented2.html"}}' "$tmp")"
printf '<!-- a note --><meta name="page-kind" content="decision"><!-- another -->\n' > "$tmp/between.html"
expect 0 "a page-kind meta between comments passes" \
  "$(printf '{"tool_name":"Artifact","cwd":"%s","tool_input":{"file_path":"between.html"}}' "$tmp")"

# Markdown: the kind is a first-line HTML comment, which renderers hide.
expect 2 "md with a bare page-kind first line (rendered as text) blocks" \
  "$(page '"file_path":"bare-kind.md"')"
printf '<!--page-kind:review-->\n# x\n' > "$tmp/tight.md"
expect 0 "md with a tight first-line comment passes" \
  "$(printf '{"tool_name":"Artifact","cwd":"%s","tool_input":{"file_path":"tight.md"}}' "$tmp")"

# Size and stdin: a large input is read in linear time; no input on stdin never hangs.
big="$tmp/big.json"
{
  printf '{"tool_name":"Artifact","cwd":"%s","tool_input":{"description":"' "$fx"
  awk 'BEGIN { for (i = 0; i < 17500; i++) printf "line %05d of a long description, \\\"quoted\\\"\\n", i }'
  printf '","n":[1,2.5,-3e2,true,false,null],"file_path":"decision.html"}}'
} > "$big"
start="$(date +%s)"
got=0; sh "$gate" < "$big" >/dev/null 2>&1 || got=$?
secs=$(( $(date +%s) - start ))
size="$(wc -c < "$big" | tr -d ' ')"
if [ "$got" -eq 0 ] && [ "$secs" -le 2 ]; then echo "ok   a $size-byte input passes in ${secs}s"
else echo "FAIL a $size-byte input: exit $got in ${secs}s (want 0 within 2s)"; fail=1; fi
# A watchdog, so a gate that hangs fails this test instead of stalling the suite.
for how in closed terminal; do
  case "$how" in
    closed) sh "$gate" <&- >/dev/null 2>&1 & ;;
    terminal)
      # A terminal on stdin, where one exists; skipped (and said so) where none does.
      if ! true 2>/dev/null </dev/tty; then echo "skip a terminal on stdin (no /dev/tty here)"; continue; fi
      sh "$gate" </dev/tty >/dev/null 2>&1 & ;;
  esac
  pid=$!
  ( sleep 5; kill "$pid" 2>/dev/null ) &
  dog=$!
  got=0; wait "$pid" || got=$?
  kill "$dog" 2>/dev/null; wait "$dog" 2>/dev/null
  if [ "$got" -eq 2 ]; then echo "ok   no hook input ($how stdin) blocks at once"
  else echo "FAIL no hook input ($how stdin): exit $got, want 2"; fail=1; fi
done

[ "$fail" -eq 0 ] && echo "gate.test.sh: all passed"
exit "$fail"
