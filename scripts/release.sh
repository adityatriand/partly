#!/bin/zsh
# One release command (maintainer only). Updates come from the "Partly updates" Google Drive folder.
#   ./scripts/release.sh                 bump the patch, commit, push, build, upload with rclone, write version.txt
#   ./scripts/release.sh minor|major     bump that part instead
#   ./scripts/release.sh --manual        same through the build, then copy the Drive file names into ~/Downloads
#   ./scripts/release.sh --finish        after a manual replace: write version.txt with rclone, then clean up
#   ./scripts/release.sh --note "…"      extra sentence in the version commit
set -euo pipefail
cd "${0:A:h}/.."

REMOTE="partly"   # rclone remote rooted at the "Partly updates" folder
ASSET="Partly-macos-aarch64.dmg"
KEY="macos-aarch64"
DOWNLOADS="$HOME/Downloads"
VERSION_FILES=(VERSION)

kind=patch; mode=rclone; note=""
while (( $# )); do
  case "$1" in
    patch|minor|major) kind="$1" ;;
    --manual) mode=manual ;;
    --finish) mode=finish ;;
    --note) note="${2:?Pass the commit note after --note}"; shift ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
  shift
done

# version.txt: the version, then the Drive id of each installer. Replace the DMG in place on Drive, so its id never changes.
write_version_txt() {
  local id size remote_size
  id=$(rclone lsjson "$REMOTE:" | python3 -c 'import json,sys; print(next((r["ID"] for r in json.load(sys.stdin) if r["Name"]==sys.argv[1]), ""))' "$ASSET")
  [[ -n "$id" ]] || { echo "$ASSET is not on Drive. Replace the existing file; do not upload a second copy." >&2; exit 1; }
  size=$(stat -f %z dist/Partly.dmg)
  remote_size=$(rclone lsjson "$REMOTE:$ASSET" | python3 -c 'import json,sys; print(json.load(sys.stdin)[0]["Size"])')
  [[ "$size" == "$remote_size" ]] || { echo "$ASSET on Drive is $remote_size bytes, the local build is $size. Replace it first." >&2; exit 1; }
  printf '%s\n%s=%s\n' "$(cat VERSION)" "$KEY" "$id" > dist/version.txt
  rclone copyto dist/version.txt "$REMOTE:version.txt"
  echo "version.txt now says $(cat VERSION)."
}

cleanup() {
  rm -rf dist "$DOWNLOADS/$ASSET" "$DOWNLOADS/version.txt"
}

if [[ "$mode" == finish ]]; then
  [[ -f dist/Partly.dmg ]] || { echo "No dist/Partly.dmg. Leave dist/ in place until the upload is done." >&2; exit 1; }
  write_version_txt
  cleanup
  exit 0
fi

unexpected=$(git status --porcelain | grep -v -E " VERSION$" || true)
[[ -z "$unexpected" ]] || { echo "Commit or stash other changes before releasing:\n$unexpected" >&2; exit 1; }

current=$(cat VERSION)
IFS=. read -r major minor patch <<< "$current"
case "$kind" in
  major) next="$((major + 1)).0.0" ;;
  minor) next="$major.$((minor + 1)).0" ;;
  patch) next="$major.$minor.$((patch + 1))" ;;
esac
echo "$next" > VERSION

git add -- "${VERSION_FILES[@]}"
git commit -q -m "Bump to $next.${note:+

$note}"
git push -q origin HEAD
echo "Pushed $next."

./scripts/build-dmg.sh

if [[ "$mode" == manual ]]; then
  cp dist/Partly.dmg "$DOWNLOADS/$ASSET"
  # The DMG keeps its Drive id when replaced in place, so reuse the id from the live version.txt (public, no rclone needed).
  file_id=$(grep -o 'versionFileID = "[^"]*"' Sources/Partly/Update.swift | cut -d'"' -f2)
  dmg_id=$(curl -sL "https://drive.usercontent.google.com/download?id=$file_id&export=download&confirm=t" | sed -n "s/^$KEY=\([A-Za-z0-9_-]*\)$/\1/p")
  printf '%s\n%s=%s\n' "$next" "$KEY" "${dmg_id:-PASTE_THE_DRIVE_FILE_ID_OF_$ASSET}" > "$DOWNLOADS/version.txt"
  echo "In the Drive folder, replace $ASSET with ~/Downloads/$ASSET (Manage versions → Upload new version, so the id stays)."
  echo "Then replace version.txt there with ~/Downloads/version.txt the same way.${dmg_id:+ It already holds the DMG id $dmg_id.}"
  echo "With the rclone remote set up, ./scripts/release.sh --finish does the version.txt step instead."
else
  rclone copyto dist/Partly.dmg "$REMOTE:$ASSET"
  write_version_txt
  cleanup
fi
