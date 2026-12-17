#!/bin/sh
# Installs, for a Claude Code cloud environment, the owner's baseline plugins and the plugins each
# checked-out repository turns on.
#
# A cloud session never shows the workspace trust dialog, so it ignores extraKnownMarketplaces
# and enabledPlugins in a repository's .claude/settings.json, and plugins load only if they are
# installed before Claude Code starts. So the environment's setup script, which runs before
# Claude Code, installs them. Make the setup script these two lines (README, "Cloud sessions"):
#
#   claude plugin marketplace add mcurcio/skills || true
#   sh "$HOME/.claude/plugins/marketplaces/mcurcio-skills/scripts/cloud-setup.sh" || true
#
# The first line fetches this repository, and with it this script. Two settings sources are
# read, in order, each the same way:
#   1. This repository's cloud/settings.json: the baseline every cloud session gets.
#   2. Each checked-out repository's .claude/settings.json. The setup script starts in the
#      directory that holds the checkouts; pass another directory as the first argument.
# Every GitHub marketplace and plugin a source turns on is installed at user scope, so a
# repository's settings are trusted as if its folder had been. If any repository has a .beads
# directory, the beads issue tracker's CLI (bd) is installed too: the tool only, so no bd command
# runs in a repository and no repository file is changed.
# A failure is printed and skipped: a failing setup script would stop the session starting.
set -u

# The bd version to install. Pinned; bump it by hand.
BD_VERSION=1.3.4

# Adds the GitHub marketplaces and installs the plugins that one settings file turns on.
install_from() {
  [ -f "$1" ] || return 0
  jq -r '.extraKnownMarketplaces // {} | to_entries[]
    | select(.value.source.source == "github") | .value.source.repo' "$1" |
    while read -r repo; do claude plugin marketplace add "$repo" || true; done
  jq -r '.enabledPlugins // {} | to_entries[] | select(.value == true) | .key' "$1" |
    while read -r plugin; do claude plugin install "$plugin" || true; done
}

install_from "$(dirname "$0")/../cloud/settings.json"
for settings in "${1:-.}"/*/.claude/settings.json; do
  install_from "$settings"
done

for beads in "${1:-.}"/*/.beads; do
  [ -d "$beads" ] || continue
  case "$(bd version 2>/dev/null)" in
    "bd version $BD_VERSION "*) ;;
    *) npm install -g "@beads/bd@$BD_VERSION" || true ;;
  esac
  break
done
exit 0
