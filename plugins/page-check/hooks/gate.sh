#!/bin/sh
# PreToolUse hook on the Artifact tool: a page publish must declare its page kind.
# Reads the hook's JSON on stdin. Exits 0 to let the call through; exits 2 with a one-line
# reason on stderr to block it (Claude sees the reason). Any internal error also exits 2, and
# hooks.json sets "onFailure": "block", so a gate that cannot decide never lets a page through.
#
# What counts as a page publish: tool_input.action absent or "publish", and tool_input.file_path
# ending in .html or .md (a relative path is resolved against cwd). Every other call passes.
# The declaration: .html has <meta name="page-kind" content="K">; .md has "page-kind: K" as its
# first line. K is one of decision, review, briefing, report, knowledge (rules:pages section 0).
set -eu

block() { echo "page-check: $*" >&2; exit 2; }
trap 'rc=$?; [ "$rc" -eq 0 ] || [ "$rc" -eq 2 ] || { echo "page-check: internal error ($rc); publish blocked" >&2; exit 2; }' EXIT

kinds='decision|review|briefing|report|knowledge'

# A small JSON reader in POSIX awk: checks the whole input is one well-formed JSON object and
# prints "<path>\t<value>" for the string values the gate needs, whatever the key order or
# whitespace. Exits 1 on malformed input.
fields="$(awk -v want='tool_name cwd tool_input.action tool_input.file_path' '
function fail() { exit 1 }
function ws() { while (p <= n && index(" \t\r\n", substr(s, p, 1))) p++ }
function str(   c, out, h) {
  if (substr(s, p, 1) != "\"") fail()
  p++; out = ""
  while (p <= n) {
    c = substr(s, p, 1)
    if (c == "\"") { p++; return out }
    if (c == "\\") {
      p++; c = substr(s, p, 1)
      if (c == "n") c = "\n"; else if (c == "t") c = "\t"; else if (c == "r") c = "\r"
      else if (c == "b" || c == "f") c = " "
      else if (c == "u") { h = substr(s, p + 1, 4); if (h !~ /^[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]$/) fail(); c = "?"; p += 4 }
      else if (c != "\"" && c != "\\" && c != "/") fail()
    }
    out = out c; p++
  }
  fail()
}
function value(path,   c, k, v, lit) {
  ws(); c = substr(s, p, 1)
  if (c == "{") {
    p++; ws()
    if (substr(s, p, 1) == "}") { p++; return }
    while (1) {
      ws(); k = str(); ws()
      if (substr(s, p, 1) != ":") fail()
      p++; value(path == "" ? k : path "." k); ws(); c = substr(s, p, 1); p++
      if (c == "}") return
      if (c != ",") fail()
    }
  }
  if (c == "[") {
    p++; ws()
    if (substr(s, p, 1) == "]") { p++; return }
    while (1) {
      value(path "[]"); ws(); c = substr(s, p, 1); p++
      if (c == "]") return
      if (c != ",") fail()
    }
  }
  if (c == "\"") {
    v = str()
    if (index(" " want " ", " " path " ")) { gsub(/[\t\n]/, " ", v); print path "\t" v }
    return
  }
  lit = substr(s, p)
  if (match(lit, /^(true|false|null|-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][-+]?[0-9]+)?)/)) { p += RLENGTH; return }
  fail()
}
{ s = s $0 "\n" }
END {
  n = length(s); p = 1; ws()
  if (substr(s, p, 1) != "{") exit 1
  value(""); ws()
  if (p <= n) exit 1
}')" || block "could not parse the hook input as JSON; publish blocked"

field() { printf '%s\n' "$fields" | awk -F '\t' -v k="$1" '$1 == k { print substr($0, length(k) + 2); exit }'; }

tool="$(field tool_name)"
[ -z "$tool" ] || [ "$tool" = Artifact ] || exit 0

action="$(field tool_input.action)"
[ -z "$action" ] || [ "$action" = publish ] || exit 0

file="$(field tool_input.file_path)"
case "$file" in
  *.html | *.md) ;;
  *) exit 0 ;;
esac
case "$file" in
  /*) ;;
  *)
    cwd="$(field cwd)"
    [ -n "$cwd" ] || block "page $file is a relative path and the hook input has no cwd; publish blocked"
    file="${cwd%/}/$file"
    ;;
esac
[ -r "$file" ] || block "cannot read the page $file; publish blocked"

request_note="(a request is never a page: ask it in chat)"
case "$file" in
  *.html)
    kind="$(tr '\n\r' '  ' < "$file" \
      | grep -oiE '<meta[^>]*name=["'"'"']page-kind["'"'"'][^>]*>' \
      | head -n 1 \
      | sed -nE 's/.*[Cc][Oo][Nn][Tt][Ee][Nn][Tt]=["'"'"']([^"'"'"']*)["'"'"'].*/\1/p')" || kind=""
    where='<meta name="page-kind" content="K"> in its <head>'
    ;;
  *.md)
    kind="$(head -n 1 "$file" | tr -d '\r' | sed -nE 's/^page-kind:[[:space:]]*([^[:space:]]*)[[:space:]]*$/\1/p')" || kind=""
    where='"page-kind: K" as its first line'
    ;;
esac

[ -n "$kind" ] || block "the page declares no kind: add $where, K one of ${kinds} $request_note"
printf '%s\n' "$kind" | grep -qxE "$kinds" \
  || block "page kind \"$kind\" is not one of ${kinds} $request_note"
exit 0
