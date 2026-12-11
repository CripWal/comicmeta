#!/usr/bin/env bash
#
# Regenerates the animated terminal showcase from the asciicast recordings in
# docs/showcase/recordings.
#
# Usage:
#   ./docs/showcase/render.sh                 # render into build/showcase
#   ./docs/showcase/render.sh --check         # render and verify reproducibility
#   ./docs/showcase/render.sh --output DIR    # render into DIR
#
# The renderer is the termframe fork with --cast support. Point TERMFRAME_BIN at
# a specific binary or put it on PATH. See docs/showcase/README.md for the
# pinned version and installation instructions.

set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
showcase="$root/docs/showcase"
recordings="$showcase/recordings"
output="$root/build/showcase"
check=0

usage() {
    sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

while (($#)); do
    case "$1" in
        --check)
            check=1
            shift
            ;;
        --output)
            output="${2:?--output requires a directory}"
            shift 2
            ;;
        -h | --help)
            usage
            exit 0
            ;;
        *)
            echo "error: unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

termframe="${TERMFRAME_BIN:-termframe}"
if ! command -v "$termframe" >/dev/null 2>&1; then
    echo "error: renderer not found: $termframe" >&2
    echo "install it as described in docs/showcase/README.md" >&2
    exit 1
fi
help=$("$termframe" --help 2>&1 || true)
if [[ "$help" != *"--cast"* ]]; then
    echo "error: $termframe does not support --cast" >&2
    echo "install the pinned renderer from docs/showcase/README.md" >&2
    exit 1
fi

echo "renderer: $("$termframe" --version)"
mkdir -p "$output"

for name in browse menu review review-convert settings; do
    "$termframe" --cast "$recordings/$name.cast" -o "$output/$name.svg" \
        --window-style macos \
        --theme everblush \
        --title comicmeta \
        --mode light \
        --max-idle 2500
done

python3 - "$output" <<'PY'
import glob
import os
import sys
import xml.etree.ElementTree as ET

directory = sys.argv[1]
failed = False
for path in sorted(glob.glob(os.path.join(directory, "*.svg"))):
    name = os.path.basename(path)
    try:
        tree = ET.parse(path)
    except ET.ParseError as error:
        print(f"invalid XML: {name}: {error}", file=sys.stderr)
        failed = True
        continue
    ids = [element.get("id") for element in tree.iter() if element.get("id")]
    duplicates = sorted({value for value in ids if ids.count(value) > 1})
    if duplicates:
        print(f"duplicate IDs: {name}: {duplicates}", file=sys.stderr)
        failed = True
if failed:
    sys.exit(1)
print("validation: XML well-formed, element IDs unique")
PY

failed=0
verified=0

echo
echo "published-asset reproducibility:"
for name in browse menu; do
    if cmp -s "$output/$name.svg" "$showcase/$name.svg"; then
        echo "  VERIFIED     $name.svg      byte-identical to the published asset"
        verified=$((verified + 1))
    else
        echo "  FAILED       $name.svg      differs from the published asset" >&2
        failed=1
    fi
done
for name in review review-convert settings; do
    echo "  ALTERNATE    $name.svg      recovered earlier recording; published asset retained"
done
echo "  UNAVAILABLE  browse-cover.svg  no recovered recording; published asset retained"
echo "  summary: $verified of 6 published animations verified byte-for-byte (2 expected)"

if ((check)); then
    if ((verified != 2)); then
        failed=1
    fi
    exit "$failed"
fi

echo
echo "output: $output"
