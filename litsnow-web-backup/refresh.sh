#!/bin/sh
# Regenerate the committed backup bundle of the web client clone and leave it
# staged in the parent repository. Called by the post-commit hook that
# install-hook.cmd drops into the clone.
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

# Stage it in the repository that holds litsnow-web-backup (the Litsnow repo),
# so committing the bundle is a plain `git commit` there.
parent="$(git -C "$backup" rev-parse --show-toplevel 2>/dev/null)" || parent=""
if [ -z "$parent" ]; then
	echo "warning: $backup is not inside a git repository; bundle left unstaged" >&2
	exit 0
fi

if git -C "$parent" add -- "$out" 2>/dev/null; then
	echo "staged in $parent; commit it with: git -C \"$parent\" commit"
else
	echo "warning: could not stage the bundle in $parent" >&2
fi
