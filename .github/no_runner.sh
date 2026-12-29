#!/usr/bin/env bash
# Some days GitHub has no free macOS runner. A job then waits fifteen minutes and is cancelled with the note "The job
# was not acquired by Runner of type hosted even after multiple attempts". Nothing ran, so nothing was tested, yet the
# run counts as failed.
#
#   no_runner.sh gate    The gate job of ci.yml, the one check main requires. It fails when another job of the run
#                        failed, or was cancelled for any other reason (a timeout, say). A job that got no runner
#                        fails it too while attempts are left, and is let through on the last attempt.
#   no_runner.sh rerun   rerun.yml. When a job of the run got no runner and attempts are left, it runs the failed
#                        jobs again.
#
# Needs gh and, in the environment, GH_TOKEN, REPO (owner/name) and RUN_ID. BY_HAND=true (rerun) skips the check
# that the run is still the newest one for its branch.
set -euo pipefail

LAST_ATTEMPT=4   # the first run and three more

mode="${1:-}"
case "$mode" in gate|rerun) ;; *) echo "usage: no_runner.sh gate|rerun" >&2; exit 2 ;; esac
: "${REPO:?}" "${RUN_ID:?}"

run="$(gh api "repos/$REPO/actions/runs/$RUN_ID" --jq '[.run_attempt, .workflow_id, .event, .head_branch] | @tsv')"
IFS=$'\t' read -r attempt workflow event branch <<< "$run"

# Every job of this attempt: id, status, conclusion, name. Jobs that were not run again are listed with their old result.
jobs="$(gh api --paginate "repos/$REPO/actions/runs/$RUN_ID/attempts/$attempt/jobs" \
  --jq '.jobs[] | [.id, .status, .conclusion // "none", .name] | @tsv')"

got_no_runner() {   # JOB_ID
  local notes
  notes="$(gh api "repos/$REPO/check-runs/$1/annotations" --jq '.[].message')"
  grep -q 'was not acquired by Runner' <<< "$notes"
}

bad() { if [ "$mode" = gate ]; then echo "::error::$1"; else echo "$1"; fi; failed=1; }   # an error only in the gate

failed=0
no_runner=''
while IFS=$'\t' read -r id status conclusion name; do
  [ "$name" = "${GITHUB_JOB:-}" ] && continue          # the gate job itself, still running
  case "$status/$conclusion" in
    completed/success|completed/skipped|completed/neutral) ;;
    completed/cancelled)
      if got_no_runner "$id"; then
        no_runner="$no_runner${no_runner:+, }$name"
      else
        bad "$name was cancelled."
      fi ;;
    completed/*) bad "$name: $conclusion." ;;
    *) bad "$name has not finished ($status). Add it to the needs of the gate job." ;;
  esac
done <<< "$jobs"

case "$mode" in
  gate)
    [ "$failed" = 0 ] || exit 1
    if [ -z "$no_runner" ]; then echo "Every job passed."; exit 0; fi
    if [ "$attempt" -lt "$LAST_ATTEMPT" ]; then
      echo "::error::GitHub gave no runner to: $no_runner (attempt $attempt of $LAST_ATTEMPT). rerun.yml runs the failed jobs again."
      exit 1
    fi
    echo "::warning::GitHub gave no runner to: $no_runner, in $attempt attempts. These jobs did not run on this commit. Every job still has to pass on main before a release."
    ;;
  rerun)
    if [ -z "$no_runner" ]; then echo "No job was left without a runner. Nothing to run again."; exit 0; fi
    if [ "$attempt" -ge "$LAST_ATTEMPT" ]; then echo "No runner for: $no_runner. Attempt $attempt was the last one."; exit 0; fi
    if [ "${BY_HAND:-false}" != true ]; then
      # A run that is no longer the newest for its branch would cancel the newer one (ci.yml: cancel-in-progress).
      newest="$(gh api -X GET "repos/$REPO/actions/workflows/$workflow/runs" -f branch="$branch" -f event="$event" \
        -F per_page=1 --jq '.workflow_runs[0].id')"
      if [ "$newest" != "$RUN_ID" ]; then echo "Run $newest is newer on $branch. Leaving this one alone."; exit 0; fi
    fi
    echo "No runner for: $no_runner. Running the failed jobs again (attempt $((attempt + 1)) of $LAST_ATTEMPT)."
    gh run rerun "$RUN_ID" --failed -R "$REPO"
    ;;
esac
