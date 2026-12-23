#!/bin/bash
# Run the same checks on a hosted machine or in an isolated Studio checkout.
set -euo pipefail
platform=${1:?expected macOS, iOS or visionOS}
root=${SCRATCH:-${RUNNER_TEMP:?}}/SpatialRig-$platform
mkdir -p "$root"
case "$platform" in
  macOS)
    /usr/bin/python3 scripts/verify-kg.py
    flags=(--scratch-path "$root/build" --cache-path "$root/cache"
           --config-path "$root/config" --security-path "$root/security" --manifest-cache local)
    swift build "${flags[@]}"
    swift test "${flags[@]}" 2>&1 | tee "$root/tests.log"
    if grep -Ei 'Test Case .* skipped|XCTSkip|[1-9][0-9]* tests? skipped' "$root/tests.log"; then
      echo 'Skipped tests are not passing tests.' >&2
      exit 1
    fi
    ;;
  iOS|visionOS)
    xcodebuild -scheme SpatialRig -destination "generic/platform=$platform" \
      -derivedDataPath "$root/derived" -clonedSourcePackagesDirPath "$root/packages" \
      -packageCachePath "$root/cache" CODE_SIGNING_ALLOWED=NO build
    ;;
  *) exit 2 ;;
esac
