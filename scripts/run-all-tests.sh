#!/usr/bin/env bash
# Runs every tests/test-*.sh script, keeps going after failures, and prints a
# summary. Exits non zero when a script fails or a check fails.
set -u

root=$(cd "$(dirname "$0")/.." && pwd) || exit 1
cd "$root" || exit 1

scripts_run=0
scripts_failed=0
checks_passed=0
checks_failed=0
checks_skipped=0
failed_list=""

for test_script in tests/test-*.sh; do
  [ -f "$test_script" ] || continue
  scripts_run=$((scripts_run + 1))
  printf '\n=== %s ===\n' "$test_script"

  output=$(bash "$test_script" 2>&1)
  status=$?
  printf '%s\n' "$output"

  passed=$(printf '%s\n' "$output" | grep -c '^pass ')
  failed=$(printf '%s\n' "$output" | grep -c '^FAIL ')
  skipped=$(printf '%s\n' "$output" | grep -c '^skip ')

  checks_passed=$((checks_passed + passed))
  checks_failed=$((checks_failed + failed))
  checks_skipped=$((checks_skipped + skipped))

  if [ "$status" -ne 0 ]; then
    scripts_failed=$((scripts_failed + 1))
    failed_list="$failed_list $test_script"
  fi
done

if [ "$scripts_run" -eq 0 ]; then
  printf '\nNo test scripts were found in tests/.\n'
  exit 1
fi

printf '\n----------------------------------------\n'
printf 'Scripts run:    %d\n' "$scripts_run"
printf 'Scripts failed: %d\n' "$scripts_failed"
printf 'Checks passed:  %d\n' "$checks_passed"
printf 'Checks failed:  %d\n' "$checks_failed"
printf 'Checks skipped: %d\n' "$checks_skipped"

if [ "$scripts_failed" -ne 0 ] || [ "$checks_failed" -ne 0 ]; then
  printf '\nResult: FAIL\n'
  if [ -n "$failed_list" ]; then
    printf 'Scripts that failed:%s\n' "$failed_list"
  fi
  exit 1
fi

printf '\nResult: PASS\n'
exit 0
