#!/usr/bin/env bash
# Captures the App Store listing screenshots on iOS simulators.
#
# Drives integration_test/store_screenshots_test.dart with `flutter drive`
# against each simulator in $LOTTI_IOS_DEVICES (booting the ones that are not
# running), once per theme, and collects the PNGs the driver writes into
# $LOTTI_SCREENSHOT_DIR/<device-slug>/.
#
# No window pinning is needed here, unlike the Android script: the simulators
# render at their device's native size, and Apple's listing sizes *are* device
# sizes — the 6.9" iPhone slot takes 1320x2868 (iPhone 17 Pro Max) and the 13"
# iPad slot takes 2064x2752 (iPad Pro 13-inch). The status bar is overridden
# to Apple's marketing convention (9:41, full battery, full signal) for the
# run and cleared afterwards. It shows up because this script, not the
# device, takes the PNGs: the device-side plugin renders the Flutter view
# alone, so the test announces each capture point
# (a <name>.request file in <ack-dir>) and holds the screen until this
# script has taken the whole screen with `simctl io screenshot`, flattened it
# to opaque RGB with strip_alpha.py (App Store Connect rejects an alpha
# channel) and acknowledged by touching <ack-dir>/<name>.done — a directory
# inside the app's sandbox, which on a simulator is a plain host directory.
# LOTTI_SIMULATOR_UDID tells the driver to leave the device-side bytes
# unwritten.
#
# The app is built once per theme and that one simulator binary is driven on
# every device. The theme is a dart-define, compiled in, so a drive that built
# for itself paid a full Xcode build per device and theme — most of the CI
# job. A drive that hangs (a launch that never reports its VM service) is
# killed after LOTTI_DRIVE_TIMEOUT and retried once, instead of eating the
# whole job's budget.
#
#   FLUTTER               flutter command (default: fvm flutter)
#   LOTTI_IOS_DEVICES     simulator names, ';'-separated
#                         (default: "iPhone 17 Pro Max;iPad Pro 13-inch (M5)")
#   LOTTI_SCREENSHOT_DIR  output directory (default: build/store_screenshots/ios)
#   LOTTI_STORE_THEMES    space-separated themes (default: "dark light")
#   LOTTI_MANUAL_LOCALE   fixture locale (default: en)
#   LOTTI_DRIVE_TIMEOUT   seconds one drive may take (default: 900, about
#                         twice the slowest healthy drive seen on CI, 7.3 min)
#
# Finding, booting and dressing the simulators is ios_simulator_lib.sh, shared
# with ios_preview.sh; LOTTI_STORE_STATUS_TIME is documented there.
set -euo pipefail

FLUTTER=${FLUTTER:-fvm flutter}
DEVICES=${LOTTI_IOS_DEVICES:-iPhone 17 Pro Max;iPad Pro 13-inch (M5)}
OUT=${LOTTI_SCREENSHOT_DIR:-build/store_screenshots/ios}
THEMES=${LOTTI_STORE_THEMES:-dark light}
LOCALE=${LOTTI_MANUAL_LOCALE:-en}
DRIVE_TIMEOUT=${LOTTI_DRIVE_TIMEOUT:-900}
TARGET=integration_test/store_screenshots_test.dart
APP=build/ios/iphonesimulator/Runner.app
SCRIPT_DIR=$(dirname "$0")

# shellcheck source=tool/store_screenshots/ios_simulator_lib.sh
source "$SCRIPT_DIR/ios_simulator_lib.sh"

# The drive and its watchdog run in process groups of their own, which a
# Ctrl-C at the terminal does not reach: an exit, of any kind, ends them
# before the simulators are released.
drive_pid=
watchdog_pid=
cleanup() {
  local pid
  for pid in "$drive_pid" "$watchdog_pid"; do
    [ -n "$pid" ] || continue
    kill -TERM -- "-$pid" >/dev/null 2>&1 || true
    wait "$pid" 2>/dev/null || true
  done
  release_simulators
}
trap cleanup EXIT

IFS=';' read -r -a device_names <<<"$DEVICES"

# A stale frame from an earlier run must not survive into this set, nor
# satisfy the driver's check for a capture that never happened.
for name in "${device_names[@]}"; do
  mkdir -p "$OUT/$(slug_for "$name")"
  rm -f "$OUT/$(slug_for "$name")"/*.png
done

# Serves the test's capture requests on simulator $1: the test leaves
# <name>.request in its handoff directory (inside the app's sandbox, a plain
# host directory) and waits; this takes the whole screen with `simctl io
# screenshot`, flattens it, and acknowledges with <name>.done. Polled rather
# than read off the drive output, which Flutter 3.50's `flutter drive` no
# longer relays for a simulator app. Runs until it is killed with its drive.
serve_capture_requests() {
  local udid=$1 device_out=$2 root req shot ack_dir
  root="$HOME/Library/Developer/CoreSimulator/Devices/$udid/data/Containers/Data/Application"
  # A request left by an earlier drive must not be answered with this one's
  # screen.
  rm -f "$root"/*/tmp/lotti-store-capture/*.request
  while :; do
    for req in "$root"/*/tmp/lotti-store-capture/*.request; do
      [ -e "$req" ] || continue
      shot=$(basename "$req" .request)
      ack_dir=$(dirname "$req")
      rm -f "$req"
      if xcrun simctl io "$udid" screenshot --type=png \
        "$device_out/$shot.png" >/dev/null &&
        # simctl writes RGBA; App Store Connect rejects any alpha channel
        # (with its wrong-dimensions message, confusingly).
        python3 "$SCRIPT_DIR/strip_alpha.py" "$device_out/$shot.png" >/dev/null; then
        # Only now may the test move on to the next screen.
        touch "$ack_dir/$shot.done"
        echo "captured $device_out/$shot.png"
      else
        echo "::error::capturing $shot failed; the test will time out" >&2
      fi
    done
    sleep 0.2
  done
}

# One drive of the prebuilt app on simulator $1, taking each PNG the test
# asks for into $2.
drive_once() {
  local udid=$1 device_out=$2 poller status=0
  serve_capture_requests "$udid" "$device_out" &
  poller=$!
  LOTTI_SCREENSHOT_DIR="$device_out" LOTTI_SIMULATOR_UDID="$udid" $FLUTTER drive \
    --driver=test_driver/manual_screenshots_driver.dart \
    --target="$TARGET" \
    --use-application-binary="$APP" \
    -d "$udid" || status=$?
  kill "$poller" >/dev/null 2>&1 || true
  wait "$poller" 2>/dev/null || true
  return "$status"
}

# drive_once, killed together with everything it started (flutter, simctl,
# the log reader) once it outlives DRIVE_TIMEOUT. Returns 124 on a timeout.
drive_bounded() {
  local flag status=0
  flag=$(mktemp -u)
  set -m # each background job gets its own process group, so one kill reaches all
  drive_once "$@" &
  drive_pid=$!
  # Quiet: an orphan holding the step's stdout would keep the CI step open.
  (sleep "$DRIVE_TIMEOUT" && touch "$flag" && kill -TERM -- "-$drive_pid") >/dev/null 2>&1 &
  watchdog_pid=$!
  set +m
  wait "$drive_pid" || status=$?
  kill -- "-$watchdog_pid" >/dev/null 2>&1 || true
  drive_pid=
  watchdog_pid=
  if [ -e "$flag" ]; then
    rm -f "$flag"
    return 124
  fi
  return "$status"
}

for theme in $THEMES; do
  # Built before a simulator boots, so a build failure fails without a
  # simulator log to wade through.
  echo "== build: locale=$LOCALE theme=$theme =="
  $FLUTTER build ios --simulator --debug --target="$TARGET" \
    --dart-define=LOTTI_MANUAL_LOCALE="$LOCALE" \
    --dart-define=LOTTI_STORE_THEME="$theme"

  for name in "${device_names[@]}"; do
    claim_simulator "$name"
    udid=$SIM_UDID
    device_out="$OUT/$(slug_for "$name")"
    echo "== store screenshots: device=$name locale=$LOCALE theme=$theme =="
    status=0
    drive_bounded "$udid" "$device_out" || status=$?
    if [ "$status" -eq 124 ]; then
      echo "::warning::drive on $name ($theme) outlived ${DRIVE_TIMEOUT}s; retrying once"
      status=0
      drive_bounded "$udid" "$device_out" || status=$?
    fi
    if [ "$status" -ne 0 ]; then
      echo "drive on $name ($theme) failed with status $status" >&2
      exit "$status"
    fi
  done
done

echo "Store screenshots written to $OUT:"
find "$OUT" -name '*.png' | sort
