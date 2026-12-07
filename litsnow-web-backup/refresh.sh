#!/bin/sh
# Regenerate the committed backup bundle of the web client clone.
# Called by the post-commit hook that install-hook.cmd drops into the clone.
set -e

root="$(git rev-parse --show-toplevel)"
backup="$root/../../litsnow-web-backup"
out="$backup/litsnow-web.bundle"

if [ ! -d "$backup" ]; then
	echo "warning: $backup not found; run this from the web client clone" >&2
	exit 1
fi

git bundle create "$out.tmp" --all >/dev/null
mv "$out.tmp" "$out"
echo "web backup refreshed: $(git rev-parse --short HEAD) -> litsnow-web.bundle"
