#!/bin/bash
# Release of SKap to Google Play and the App Store. Guide: docs/RELEASE.md
#
#   tool/release.sh check                      analyze + tests
#   tool/release.sh bump [1.0.2]               build number +1 (and a new version)
#   tool/release.sh build  [all|android|ios]   build, sign, verify; uploads nothing
#   tool/release.sh upload [all|android|ios]   Play internal testing + TestFlight
#   tool/release.sh test   [all|android|ios]   check + build + upload
#   tool/release.sh status                     what the stores have now (reads only)
#   tool/release.sh submit [all|android|ios] --yes
#                                              send this build to PRODUCTION review
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$PWD
TEAM=7DTULDR3B2
MIN_FREE_GB=6

say() { printf '\n== %s\n' "$*"; }
die() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

read_version() {
  FULL=$(sed -n 's/^version:[[:space:]]*\([^[:space:]]*\).*/\1/p' pubspec.yaml)
  [[ $FULL =~ ^[0-9]+\.[0-9]+\.[0-9]+\+[0-9]+$ ]] || die "pubspec version '$FULL' is not X.Y.Z+N"
  NAME=${FULL%+*}; BUILD=${FULL#*+}
  OUT=$ROOT/build/release/$BUILD
  AAB=$OUT/app.aab
  ARCHIVE=$OUT/Runner.xcarchive
  mkdir -p "$OUT"
}

# Hash of everything that goes into the app, so old artifacts are not uploaded.
source_hash() {
  git ls-files -co --exclude-standard -- lib assets android ios packages shaders \
      pubspec.yaml pubspec.lock l10n.yaml |
    while IFS= read -r f; do if [ -f "$f" ]; then printf '%s\0' "$f"; fi; done |
    xargs -0 shasum | shasum | cut -d' ' -f1
}

# The code must not change while it is being built.
built() { # <android|ios> <hash before the build>
  [ "$(source_hash)" = "$2" ] || die "the code changed during the $1 build: build again"
  echo "$2" > "$OUT/$1.source"
}

# Only committed code goes to the stores (the version bump may wait).
committed() {
  local dirty
  dirty=$(git status --porcelain -- lib assets android ios packages shaders pubspec.lock l10n.yaml)
  [ -z "$dirty" ] || { echo "$dirty"; die "uncommitted app code: commit or set it aside before a release"; }
}

wants() { [ "$TARGET" = all ] || [ "$TARGET" = "$1" ]; }

run_log() { # <log> <command...>: quiet, shows the end of the log on failure
  local log=$1; shift
  "$@" > "$log" 2>&1 || { grep -E 'error:|ERROR|FAILED' "$log" | head -10 || true
                          tail -20 "$log"; die "failed, full log: $log"; }
}

# Waits for both, so that one failure does not hide the other's result.
wait_both() { # <pid> <pid>
  local failed=0
  wait "$1" || failed=1
  wait "$2" || failed=1
  return $failed
}

cmd_check() {
  say "Analyze and tests"
  flutter pub get > /dev/null
  # widget_test.dart is Flutter's untouched counter template, not a test of
  # this app; test/live needs a running backend.
  local tests=()
  while IFS= read -r f; do tests+=("$f"); done < <(
    find test -name '*_test.dart' ! -path 'test/live/*' ! -path test/widget_test.dart | sort)
  flutter analyze --no-pub lib > "$OUT/analyze.log" 2>&1 & local a=$!
  flutter test --no-pub --exclude-tags live "${tests[@]}" > "$OUT/test.log" 2>&1 & local t=$!
  wait_both $a $t || { tail -15 "$OUT/analyze.log" "$OUT/test.log"; die "checks failed"; }
  echo "OK (skipped: test/live, test/widget_test.dart)"
}

cmd_bump() {
  local name=${1:-$NAME}
  [[ $name =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "version must be X.Y.Z, got '$name'"
  sed -i '' "s/^version:.*/version: $name+$((BUILD + 1))/" pubspec.yaml
  echo "$FULL -> $name+$((BUILD + 1))"
}

build_android() {
  say "Android: AAB $FULL"
  [ -f android/key.properties ] || die "android/key.properties is missing: the AAB would get the debug key"
  rm -f "$OUT/android.source"
  local before; before=$(source_hash)
  run_log "$OUT/android.log" flutter build appbundle --release
  local manifest code
  manifest=$(find build/app/intermediates/merged_manifest/release -name AndroidManifest.xml | head -1)
  code=$(sed -n 's/.*android:versionCode="\([0-9]*\)".*/\1/p' "$manifest" | head -1)
  [ "$code" = "$BUILD" ] || die "AAB has versionCode '$code', expected $BUILD"
  cp build/app/outputs/bundle/release/app-release.aab "$AAB"
  local cert
  cert=$("$JAVA_BIN/keytool" -printcert -jarfile "$AAB") || die "the AAB is not signed"
  case $cert in
    *"Android Debug"*) die "the AAB is signed with the debug key" ;;
    *SHA256:*) ;;
    *) die "the AAB is not signed" ;;
  esac
  built android "$before"
  echo "OK: $AAB"
}

export_options() { # <file> <export|upload>
  cat > "$1" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>destination</key><string>$2</string>
  <key>method</key><string>app-store-connect</string>
  <key>teamID</key><string>$TEAM</string>
  <key>signingStyle</key><string>automatic</string>
  <key>manageAppVersionAndBuildNumber</key><false/>
  <key>testFlightInternalTestingOnly</key><false/>
  <key>generateAppStoreInformation</key><false/>
  <key>stripSwiftSymbols</key><true/>
  <key>uploadSymbols</key><true/>
</dict></plist>
PLIST
}

# `flutter build ipa` can't sign here (the Apple team has no devices), so:
# an unsigned archive, an ad-hoc signature that carries the entitlements, and
# the real signature at export.
build_ios() {
  say "iOS: archive $FULL"
  rm -f "$OUT/ios.source"
  local before; before=$(source_hash)
  run_log "$OUT/ios-config.log" flutter build ios --release --config-only --no-codesign
  rm -rf "$ARCHIVE" "$OUT/ipa"
  run_log "$OUT/ios-archive.log" xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner \
    -configuration Release -destination 'generic/platform=iOS' \
    -archivePath "$ARCHIVE" CODE_SIGNING_ALLOWED=NO archive
  run_log "$OUT/ios-codesign.log" codesign -f -s - \
    --entitlements ios/Runner/Runner.entitlements "$ARCHIVE/Products/Applications/Runner.app"
  export_options "$OUT/export.plist" export
  run_log "$OUT/ios-export.log" xcodebuild -exportArchive -archivePath "$ARCHIVE" \
    -exportPath "$OUT/ipa" -exportOptionsPlist "$OUT/export.plist" -allowProvisioningUpdates

  local x app got ent
  x=$(mktemp -d "$OUT/verify.XXXXXX")
  unzip -q "$OUT"/ipa/*.ipa -d "$x"
  app=$x/Payload/Runner.app
  ent=$OUT/entitlements.plist
  codesign --verify --deep --strict "$app" || die "the IPA's signature is broken"
  codesign -d --entitlements - --xml "$app" 2>/dev/null > "$ent"
  got=$(plutil -extract CFBundleShortVersionString raw "$app/Info.plist")+$(plutil -extract CFBundleVersion raw "$app/Info.plist")
  rm -rf "$x"
  [ "$got" = "$FULL" ] || die "the IPA is $got, expected $FULL"
  local need
  for need in '<string>production' applinks:sinaisar.app applesignin; do
    grep -q "$need" "$ent" || die "the IPA lacks the entitlement '$need'"
  done
  built ios "$before"
  echo "OK: $ARCHIVE"
}

cmd_build() {
  local free
  free=$(df -g "$ROOT" | awk 'NR==2 {print $4}')
  [ "$free" -ge "$MIN_FREE_GB" ] || die "only $free GB free, need $MIN_FREE_GB (keep build/app, clean DerivedData)"
  # One after the other: both use the same Flutter build folder.
  if wants android; then build_android; fi
  if wants ios; then build_ios; fi
}

fresh() { # <android|ios>
  [ -f "$OUT/$1.source" ] || die "no $1 build of $FULL: run tool/release.sh build $1"
  [ "$(cat "$OUT/$1.source")" = "$(source_hash)" ] ||
    die "the code changed after the $1 build of $FULL: build again"
}

upload_ios() {
  export_options "$OUT/upload.plist" upload
  xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportPath "$OUT/upload" \
    -exportOptionsPlist "$OUT/upload.plist" -allowProvisioningUpdates > "$OUT/ios-upload.log" 2>&1 ||
    { grep -v Progress "$OUT/ios-upload.log" | tail -20; echo "iOS: UPLOAD FAILED"; return 1; }
  echo "iOS: $FULL is in App Store Connect (TestFlight), Apple is processing it"
}

upload_android() {
  python3 tool/store_api.py play-upload "$AAB" "$FULL" || { echo "Android: UPLOAD FAILED"; return 1; }
}

cmd_upload() {
  # Everything is checked before the first upload starts.
  committed
  if wants android; then fresh android; python3 tool/store_api.py play-preflight "$FULL"; fi
  if wants ios; then fresh ios; fi
  say "Upload $FULL for testing ($TARGET)"
  local a=0 i=0
  if wants android; then upload_android & a=$!; fi
  if wants ios; then upload_ios & i=$!; fi
  local failed=0
  if [ $a != 0 ]; then wait $a || failed=1; fi
  if [ $i != 0 ]; then wait $i || failed=1; fi
  [ $failed = 0 ] || die "not everything was uploaded; repeat only the failed one: upload android|ios"
}

read_version
CMD=${1:-help}
[ $# -gt 0 ] && shift
if [ "$CMD" = bump ]; then cmd_bump "$@"; exit; fi

TARGET=all; YES=
for arg in "$@"; do
  case $arg in
    all|android|ios) TARGET=$arg ;;
    --yes) YES=1 ;;
    *) die "unknown argument '$arg'" ;;
  esac
done
JAVA_BIN=/opt/homebrew/opt/openjdk@17/bin

case $CMD in
  check) cmd_check ;;
  build) cmd_build ;;
  upload) cmd_upload ;;
  test)
    committed
    # A missing key or a used build number shows up before the long build.
    if wants android; then python3 tool/store_api.py play-preflight "$FULL"; fi
    cmd_check; cmd_build; cmd_upload ;;
  status) python3 tool/store_api.py status "$FULL" ;;
  submit)
    [ -n "$YES" ] || die "submit sends $FULL to production review ($TARGET): add --yes"
    python3 tool/store_api.py submit "$TARGET" "$FULL" ;;
  *) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//' ;;
esac
