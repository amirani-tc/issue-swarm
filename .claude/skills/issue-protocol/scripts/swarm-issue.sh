#!/usr/bin/env bash
# Helper for the GitHub issue protocol (see .claude/skills/issue-protocol/SKILL.md).
# Run from inside the repo. Refuses public repos and credential-like text.
#
#   swarm-issue.sh setup-labels
#   swarm-issue.sh new   <title> <body-file> [type:task|type:epic]
#   swarm-issue.sh post  <issue#> <agent> <KIND> <body-file>
#   swarm-issue.sh state <issue#> <planned|in-progress|ready-for-verification|verified-done|blocked|needs-human>
#   swarm-issue.sh claim <issue#> <agent>
#   swarm-issue.sh list  [status]
#   swarm-issue.sh report
#   swarm-issue.sh --help
set -euo pipefail

STATES=(planned in-progress ready-for-verification verified-done blocked needs-human)
KINDS=(PLAN DECISION ASSUMPTION FINDINGS COST READY-FOR-VERIFICATION TEST-RESULT REVIEW VERDICT BLOCKED NEEDS-HUMAN)

die() { echo "error: $*" >&2; exit 1; }
contains() { local x=$1; shift; for i in "$@"; do [[ $i == "$x" ]] && return 0; done; return 1; }

# Backstop: refuse text that looks like a credential.
check_secrets() {
  local f=$1
  [[ -f $f ]] || die "body file not found: $f"
  if grep -Eq 'gh[pousr]_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|xox[abp]-[A-Za-z0-9-]{10,}' "$f"; then
    die "refusing to post: $f looks like it contains a credential"
  fi
}

# Refuse to write to a public repo.
check_private() {
  local priv
  priv=$(gh repo view --json isPrivate -q .isPrivate) || die "not inside a GitHub repo"
  [[ $priv == "true" ]] || die "repo is not private; refusing to post"
}

cmd=${1:-}; shift || true
case $cmd in
  setup-labels)
    check_private
    for s in "${STATES[@]}"; do
      case $s in
        planned) c=C5DEF5 ;; in-progress) c=1D76DB ;; ready-for-verification) c=FBCA04 ;;
        verified-done) c=0E8A16 ;; blocked) c=B60205 ;; needs-human) c=D93F0B ;;
      esac
      gh label create "status:$s" --color "$c" --force >/dev/null
    done
    gh label create "type:task" --color BFD4F2 --force >/dev/null
    gh label create "type:epic" --color 5319E7 --force >/dev/null
    echo "labels ready"
    ;;
  new)
    title=${1:?title}; body=${2:?body-file}; type=${3:-type:task}
    check_private; check_secrets "$body"
    gh issue create --title "$title" --body-file "$body" --label "$type" --label "status:planned"
    ;;
  post)
    n=${1:?issue#}; agent=${2:?agent}; kind=${3:?KIND}; body=${4:?body-file}
    contains "$kind" "${KINDS[@]}" || die "unknown kind '$kind' (one of: ${KINDS[*]})"
    check_private; check_secrets "$body"
    tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
    { echo "[agent:$agent] $kind"; echo; cat "$body"; } > "$tmp"
    gh issue comment "$n" --body-file "$tmp"
    ;;
  state)
    n=${1:?issue#}; new=${2:?state}
    contains "$new" "${STATES[@]}" || die "unknown state '$new' (one of: ${STATES[*]})"
    check_private
    args=(--add-label "status:$new")
    for s in "${STATES[@]}"; do [[ $s == "$new" ]] || args+=(--remove-label "status:$s"); done
    gh issue edit "$n" "${args[@]}" >/dev/null
    echo "#$n -> status:$new"
    ;;
  claim)
    n=${1:?issue#}; agent=${2:?agent}
    check_private
    gh label create "claimed:$agent" --color EDEDED --force >/dev/null
    gh issue edit "$n" --add-label "claimed:$agent" >/dev/null
    echo "#$n claimed by $agent"
    ;;
  list)
    if [[ -n ${1:-} ]]; then gh issue list --label "status:$1" --state open
    else gh issue list --state open --limit 100; fi
    ;;
  report)
    [[ $# -eq 0 ]] || die "report takes no arguments"
    check_private
    tsv=$(gh issue list --state open --limit 1000 --json number,title,labels \
      --jq '.[] | [.number, .title, ([.labels[].name] | join(","))] | @tsv')
    printf '%s\n' "$tsv" | sort -n -t $'\t' -k1,1 | awk -F'\t' -v states="${STATES[*]}" '
      BEGIN { n = split(states, S, " "); for (i = 1; i <= n; i++) c[S[i]] = 0 }
      NF == 0 { next }
      {
        m = split($3, L, ",")
        for (i = 1; i <= m; i++)
          if (L[i] ~ /^status:/) { k = substr(L[i], 8); if (k in c) c[k]++ }
        for (i = 1; i <= m; i++)
          if (L[i] == "status:needs-human") { nh[++h] = "#" $1 " " $2; break }
      }
      END {
        for (i = 1; i <= n; i++) print "status:" S[i], c[S[i]]
        print ""
        print "Needs human:"
        if (h == 0) { print "none"; exit }
        for (i = 1; i <= h; i++) print nh[i]
      }'
    ;;
  -h|--help|help) sed -n '2,12p' "$0" ;;
  *) sed -n '2,12p' "$0"; exit 1 ;;
esac
