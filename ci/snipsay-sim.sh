#!/usr/bin/env bash
# Snipsay in the simulator: builds for testing, starts the phone, then runs the tests or films the review tour.
# Run from the app folder. Full logs stay on the runner; the public log shows only test results and errors.
# usage: snipsay-sim.sh test | record <file.mp4>
set -uo pipefail
ab=$(cd "$(dirname "$0")" && pwd)
logs="$RUNNER_TEMP/sim"; mkdir -p "$logs"

bash "$ab/xc.sh" build-for-testing -project Snipsay.xcodeproj -scheme Snipsay -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath out ARCHS=arm64 COMPILER_INDEX_STORE_ENABLE=NO CODE_SIGNING_ALLOWED=NO || exit 1
bash tools/limit.sh 240 bash tools/phone.sh phone.env > "$logs/phone.log" 2>&1 || { tail -5 "$logs/phone.log"; exit 1; }
. ./phone.env

case "$1" in
  test)
    failed=0
    for suite in SnipsayTests SnipsayUITests; do
      bash tools/limit.sh 420 bash tools/test.sh "$big" "$suite" > "$logs/$suite.out" 2>&1
      grep -hE "error:|Test Case.*(failed|skipped)|exceeded" "$suite.log" | sort -u | head -60
      echo "$suite: $(grep -c 'Test Case.*passed' "$suite.log") passed, $(grep -c 'Test Case.*failed' "$suite.log") failed"
      grep -q "TEST EXECUTE SUCCEEDED" "$suite.log" || failed=1
    done
    exit $failed ;;
  record)
    mkdir -p "$(dirname "$2")"
    bash tools/limit.sh 480 bash tools/record.sh "$big" "$2" > "$logs/record.out" 2>&1; result=$?
    grep -hE "error:|Test Case.*(started|passed|failed|skipped)|ended after|KB$" "$logs/record.out"
    [ $result = 0 ] || grep -E "Assertion|Failed|failed|Timed out|Testing started|stuck|hang" tour.log | sort -u | head -30
    exit $result ;;
  *) echo "usage: snipsay-sim.sh test | record <file.mp4>"; exit 2 ;;
esac
