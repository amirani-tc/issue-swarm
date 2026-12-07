#!/usr/bin/env bash
# Write a shared-memory file with a change log and a hash check (optimistic concurrency).
# Paths are relative to memory/, for example team/gotchas.md or agents/tester/notes.md.
#
#   mem-write.sh hash  <path>
#   mem-write.sh write <path> <expected-hash> <new-content-file> <agent> <session> <why>
#
# Read with plain tools. Take the hash before you read, write with that hash, and if it
# has changed (exit 2), re-read, merge, and retry. Org memory is never writable here.
set -euo pipefail

ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
MEM="$ROOT/memory"

die() { echo "error: $*" >&2; exit 1; }
sha() { if command -v shasum >/dev/null; then shasum -a 256 "$1" | cut -d' ' -f1; else sha256sum "$1" | cut -d' ' -f1; fi; }
hash_of() { if [[ -f $MEM/$1 ]]; then sha "$MEM/$1"; else echo none; fi; }

check_path() {  # $1=path $2=agent (optional)
  local p=$1
  [[ -n $p && $p != /* && $p != *..* ]] || die "bad path '$p' (relative to memory/, no '..')"
  case $p in
    team/*) ;;
    agents/*/*) [[ -z ${2:-} || $p == agents/$2/* ]] || die "agent '$2' may write only under agents/$2/" ;;
    org/*) die "org memory is read-only for agents" ;;
    *) die "path must start with team/ or agents/<agent>/" ;;
  esac
}

cmd=${1:-}; shift || true
case $cmd in
  hash)
    p=${1:?path}; check_path "$p" ; hash_of "$p" ;;
  write)
    p=${1:?path}; expected=${2:?expected-hash}; src=${3:?new-content-file}
    agent=${4:?agent}; session=${5:?session}; why=${6:?why}
    check_path "$p" "$agent"
    [[ -f $src ]] || die "content file not found: $src"
    mkdir -p "$MEM"
    lock="$MEM/.lock-${p//\//__}"
    for _ in 1 2 3 4 5 6 7 8 9 10; do mkdir "$lock" 2>/dev/null && break || sleep 0.2; done
    [[ -d $lock ]] || die "could not lock $p"
    trap 'rmdir "$lock" 2>/dev/null || true' EXIT
    current=$(hash_of "$p")
    if [[ $current != "$expected" ]]; then
      echo "conflict: $p changed (expected $expected, now $current). Re-read, merge, retry." >&2
      exit 2
    fi
    ts=$(date -u +%Y%m%dT%H%M%SZ)
    if [[ -f $MEM/$p ]]; then
      mkdir -p "$MEM/.history"
      cp "$MEM/$p" "$MEM/.history/${p//\//__}.$ts"
    fi
    mkdir -p "$(dirname "$MEM/$p")"
    tmp=$(mktemp "$MEM/.tmp.XXXXXX"); cp "$src" "$tmp"; mv "$tmp" "$MEM/$p"
    new=$(sha "$MEM/$p")
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$ts" "$agent" "$session" "$p" "$current" "$new" "$why" >> "$MEM/.log"
    echo "$p -> $new" ;;
  -h|--help|help) sed -n '2,9p' "$0" ;;
  *) sed -n '2,9p' "$0"; exit 1 ;;
esac
