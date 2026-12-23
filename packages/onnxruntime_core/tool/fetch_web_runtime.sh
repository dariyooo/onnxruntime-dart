#!/usr/bin/env bash
# Puts a WebAssembly runtime where the browser tests can find it.
#
# The tests skip without one, because the build is 20 MB and does not belong in
# the repository. CI unpacks the build from the same run; this does the same
# thing locally from the most recent run that still has the artifact.
#
#   tool/fetch_web_runtime.sh                  # the plain, synchronous build
#   tool/fetch_web_runtime.sh web-wasm-webgpu  # the Asyncify build
#
# The two are worth running separately: they take different paths through the
# backend, and only the second one exercises the asynchronous calls.
set -euo pipefail

build="${1:-web-wasm}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
target="$here/packages/onnxruntime_core/test/web_runtime"

run=$(gh run list --limit 30 --json databaseId --jq '.[].databaseId' | while read -r id; do
  if gh api "repos/:owner/:repo/actions/runs/$id/artifacts" \
      --jq '.artifacts[] | select(.expired == false) | .name' 2>/dev/null |
      grep -qx "onnxruntime-$build"; then
    echo "$id"
    break
  fi
done)

staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT

if [ -n "$run" ]; then
  echo "taking onnxruntime-$build from run $run"
  gh run download "$run" -n "onnxruntime-$build" -D "$staging"
  archive="$staging/runtime/$build.tar.gz"
else
  # Artifacts expire in a day; the release does not. Published component
  # first, so the base variant of a web build is base-<build>.tar.gz.
  tag=$(cd "$here" && python3 -c "
import sys; sys.path.insert(0, '.github/scripts')
import release_identity
print(release_identity.release_tag('runtime'))
")
  asset="base-$build.tar.gz"
  echo "no unexpired artifact; taking $asset from $tag"
  gh release download "$tag" --pattern "$asset" --dir "$staging" --clobber
  archive="$staging/$asset"
fi

if [ ! -f "$archive" ]; then
  echo "neither a run artifact nor a release asset holds $build." >&2
  exit 1
fi

rm -rf "$target"
mkdir -p "$target"
tar xzf "$archive" -C "$target"

loader=$(cd "$target" && ls ./*.mjs | head -1 | xargs basename)
wasm=$(cd "$target" && ls ./*.wasm | head -1 | xargs basename)

cat > "$here/packages/onnxruntime_core/test/src/web_runtime_config.dart" <<EOF
/// Written by tool/fetch_web_runtime.sh from the $build build.
///
/// Not the checked-in version. Reset it with:
///   git checkout -- test/src/web_runtime_config.dart
library;

const webRuntimeLoader = './web_runtime/$loader';
const webRuntimeWasm = './web_runtime/$wasm';

const webRuntimeVersion = '';
EOF

# The worker test spawns a script rather than a closure, so its body is its
# own program and has to be compiled before the tests run.
(cd "$here/packages/onnxruntime_core" &&
  dart compile js test/src/worker_entry.dart \
    -o test/src/worker_entry.dart.js -m >/dev/null)

echo "wrote test/src/web_runtime_config.dart -> $loader"
echo "compiled test/src/worker_entry.dart.js"
echo "now: dart test -p chrome --exclude-tags worker"
echo "and: dart test -p chrome --tags worker"
