#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)}"
cd "$PROJECT_DIR"

run() {
  /usr/bin/time -p "$@"
}

: "${CAPTURE_URL:?Set CAPTURE_URL to the exact URL to capture}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR outside the source project}"

case "$CAPTURE_DIR" in
  "$PROJECT_DIR"|"$PROJECT_DIR"/*) echo "CAPTURE_DIR must be outside source: $PROJECT_DIR" >&2; exit 1;;
esac

run mkdir -p "$CAPTURE_DIR"

set +e
run node "${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}/scripts/default-capture.mjs"
status=$?
set -e

if [[ $status -eq 75 ]]; then
  echo "Capture infrastructure/navigation was temporarily unavailable; exit 75." >&2
  exit 75
fi
if [[ $status -ne 0 ]]; then
  echo "Capture script or browser/rendering defect (exit $status)." >&2
  exit 1
fi

for image in final-desktop.png final-mobile.png; do
  if [[ ! -s "$CAPTURE_DIR/$image" ]]; then
    echo "Rendering defect: missing or empty $CAPTURE_DIR/$image" >&2
    exit 1
  fi
done

echo "Captured desktop and mobile views in $CAPTURE_DIR"
