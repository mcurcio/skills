#!/bin/sh
# PreToolUse hook on the Artifact tool: a page publish must declare its page kind.
# Reads the hook's JSON on stdin. Exits 0 to let the call through; exits 2 with a one-line
# reason on stderr to block it (Claude sees the reason). Any internal error also exits 2, and
# hooks.json sets "onFailure": "block", so a gate that cannot decide never lets a page through.
#
# What counts as a page publish: tool_input.action absent or "publish", and tool_input.file_path
# ending in .html, .htm, .md or .markdown, in any case and with any trailing whitespace (a
# relative path is resolved against cwd). Every other call passes.
# The declaration: an HTML page has <meta name="page-kind" content="K"> outside any <!-- comment -->;
# a Markdown page has "<!-- page-kind: K -->" as its first line (a comment, so renderers hide it).
# K is one of decision, review, briefing, report, knowledge (rules:pages section 0).
set -eu
# Bytes, not characters: every tool below treats the input and the page as plain bytes, so a
# UTF-8 name passes through unchanged and the awk reader stays linear.
LC_ALL=C
export LC_ALL

block() { echo "page-check: $*" >&2; exit 2; }
trap 'rc=$?; [ "$rc" -eq 0 ] || [ "$rc" -eq 2 ] || { echo "page-check: internal error ($rc); publish blocked" >&2; exit 2; }' EXIT

kinds='decision|review|briefing|report|knowledge'

# No hook input: a closed stdin or a terminal would leave the reader waiting forever. A pipe that
# stays open with nothing written is left to the hook's timeout in hooks.json (onFailure: block).
if ! true 2>/dev/null 3<&0; then block "no hook input (stdin is closed); publish blocked"; fi
[ ! -t 0 ] || block "no hook input (stdin is a terminal); publish blocked"

# A small JSON reader in POSIX awk: checks the whole input is one well-formed JSON object and
# prints "<path>\t<value>" for the string values the gate needs, whatever the key order or
# whitespace. \uXXXX escapes (surrogate pairs too) are decoded to UTF-8; a control character
# becomes a space. Linear in the input: each byte is visited once and only the wanted strings
# (at most 4096 bytes each) are copied. Exits 1 on malformed input.
fields="$(awk -v want='tool_name cwd tool_input.action tool_input.file_path' '
function fail() { exit 1 }
function ws() { while (p <= n && index(" \t\r\n", ch[p])) p++ }
function hex4(   i, d, v) {
  v = 0
  if (p + 4 > n) fail()
  for (i = 1; i <= 4; i++) {
    d = index("0123456789abcdef", tolower(ch[p + i]))
    if (!d) fail()
    v = v * 16 + d - 1
  }
  p += 4
  return v
}
function utf8(cp) {
  if (cp < 32) return " "
  if (cp < 128) return chr[cp]
  if (cp < 2048) return chr[192 + int(cp / 64)] chr[128 + cp % 64]
  if (cp < 65536) return chr[224 + int(cp / 4096)] chr[128 + int(cp / 64) % 64] chr[128 + cp % 64]
  return chr[240 + int(cp / 262144)] chr[128 + int(cp / 4096) % 64] chr[128 + int(cp / 64) % 64] chr[128 + cp % 64]
}
# Reads one string. Keeps at most `keep` bytes of it (0: skip it); sets `over` when it is longer.
function str(keep,   c, out, cp, lo) {
  if (ch[p] != "\"") fail()
  p++; out = ""; over = 0
  while (p <= n) {
    c = ch[p]
    if (c == "\"") { p++; return out }
    if (index(ctl, c)) fail()
    if (c == "\\") {
      p++; c = ch[p]
      if (c == "u") {
        cp = hex4()
        if (cp >= 55296 && cp < 56320 && ch[p + 1] == "\\" && ch[p + 2] == "u") {
          p += 2; lo = hex4()
          if (lo >= 56320 && lo < 57344) cp = 65536 + (cp - 55296) * 1024 + (lo - 56320)
          else cp = 65533
        } else if (cp >= 55296 && cp < 57344) cp = 65533
        c = utf8(cp)
      }
      else if (c == "n" || c == "t" || c == "r" || c == "b" || c == "f") c = " "
      else if (c != "\"" && c != "\\" && c != "/") fail()
    }
    if (keep) { if (length(out) < keep) out = out c; else over = 1 }
    p++
  }
  fail()
}
function value(path,   c, k, v, tok) {
  ws(); c = ch[p]
  if (c == "{") {
    p++; ws()
    if (ch[p] == "}") { p++; return }
    while (1) {
      ws(); k = str(256); if (over) k = "\001"
      ws()
      if (ch[p] != ":") fail()
      p++; value(path == "" ? k : path "." k); ws(); c = ch[p]; p++
      if (c == "}") return
      if (c != ",") fail()
    }
  }
  if (c == "[") {
    p++; ws()
    if (ch[p] == "]") { p++; return }
    while (1) {
      value(path "[]"); ws(); c = ch[p]; p++
      if (c == "]") return
      if (c != ",") fail()
    }
  }
  if (c == "\"") {
    if (index(" " want " ", " " path " ")) { v = str(4096); if (over) fail(); print path "\t" v }
    else str(0)
    return
  }
  tok = ""
  while (p <= n && length(tok) < 64 && index("-+.0123456789eEtrufalsn", ch[p])) tok = tok ch[p++]
  if (tok !~ /^(true|false|null|-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][-+]?[0-9]+)?)$/) fail()
}
BEGIN {
  RS = "\001"
  for (i = 1; i < 256; i++) chr[i] = sprintf("%c", i)
  for (i = 1; i < 32; i++) ctl = ctl chr[i]
  # split() with an empty separator gives one byte per element (every common awk does this; POSIX
  # leaves it open), so each byte is read in constant time. An awk that differs fails here.
  if (split("ab", t, "") != 2) { odd = 1; exit 3 }
}
NR > 1 { exit 1 }
{ s = $0 }
END {
  if (odd) exit 3
  if (NR != 1) exit 1
  n = split(s, ch, ""); p = 1; ws()
  if (ch[p] != "{") exit 1
  value(""); ws()
  if (p <= n) exit 1
}')" || {
  [ "$?" -ne 3 ] || block "this awk cannot split a string into bytes; publish blocked"
  block "could not parse the hook input as JSON; publish blocked"
}

field() { printf '%s\n' "$fields" | awk -F '\t' -v k="$1" '$1 == k { print substr($0, length(k) + 2); exit }'; }

tool="$(field tool_name)"
[ -z "$tool" ] || [ "$tool" = Artifact ] || exit 0

action="$(field tool_input.action)"
[ -z "$action" ] || [ "$action" = publish ] || exit 0

file="$(field tool_input.file_path)"
# Scope by the name the reader sees: case folded, trailing whitespace dropped. The exact path is
# what gets read, so a name that differs only by that whitespace is unreadable and blocks.
scope="$(printf '%s\n' "$file" | sed 's/[[:space:]]*$//' | tr '[:upper:]' '[:lower:]')"
case "$scope" in
  *.html | *.htm) type=html ;;
  *.md | *.markdown) type=md ;;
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
[ -f "$file" ] && [ -r "$file" ] || block "cannot read the page \"$file\"; publish blocked"

request_note="(a request is never a page: ask it in chat)"
case "$type" in
  html)
    # Drop <!-- comments --> (they may span lines), then join lines so a <meta> split across
    # lines is still one tag.
    kind="$(awk '
      { line = $0; out = ""
        while (line != "") {
          if (inc) { j = index(line, "-->"); if (!j) { line = ""; break }; line = substr(line, j + 3); inc = 0 }
          else { i = index(line, "<!--"); if (!i) { out = out line; break }; out = out substr(line, 1, i - 1); line = substr(line, i + 4); inc = 1 }
        }
        print out }' < "$file" \
      | tr '\n\r' '  ' \
      | grep -oiE '<meta[^>]*name=["'"'"']page-kind["'"'"'][^>]*>' \
      | head -n 1 \
      | sed -nE 's/.*[Cc][Oo][Nn][Tt][Ee][Nn][Tt]=["'"'"']([^"'"'"']*)["'"'"'].*/\1/p')" || kind=""
    where='<meta name="page-kind" content="K"> in its <head>, outside any comment'
    ;;
  md)
    kind="$(head -n 1 "$file" | tr -d '\r' \
      | sed -nE 's/^<!--[[:space:]]*page-kind:[[:space:]]*([^[:space:]]*)[[:space:]]*-->[[:space:]]*$/\1/p')" || kind=""
    where='"<!-- page-kind: K -->" as its first line'
    ;;
esac

[ -n "$kind" ] || block "the page declares no kind: add $where, K one of ${kinds} $request_note"
printf '%s\n' "$kind" | grep -qxE "$kinds" \
  || block "page kind \"$kind\" is not one of ${kinds} $request_note"
exit 0
