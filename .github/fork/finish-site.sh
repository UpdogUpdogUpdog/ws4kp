#!/usr/bin/env bash
# Add the fork's own files to the built site in dist, and refuse to go on if the build looks wrong.
#
#   finish-site.sh <domain> <ws4kp-music checkout>
set -euo pipefail

echo "$1" > dist/CNAME
# serve every file as it is, including the ones in dot folders
touch dist/.nojekyll
# the music is shared under licenses that ask for credit
cp "$2"/LICENSE* dist/music/

# the order of the track details varies from build to build, sort it so an unchanged site isn't published again
jq -cS . dist/playlist.json > dist/playlist.json.tmp
mv dist/playlist.json.tmp dist/playlist.json

fail() { echo "::error::$1"; exit 1; }

[ -s dist/index.html ] || fail 'The build has no index.html'
compgen -G 'dist/resources/*.min.js' >/dev/null || fail 'The build has no scripts'
compgen -G 'dist/resources/*.min.css' >/dev/null || fail 'The build has no styles'

listed=$(jq '.availableFiles | length' dist/playlist.json)
bundled=$(find server/music/default -name '*.mp3' | wc -l)
[ "$listed" -gt "$bundled" ] || fail "The playlist has only $listed tracks, the additional music is missing"
while IFS= read -r track; do
	[ -s "dist/music/$track" ] || fail "The playlist names a missing track: $track"
done < <(jq -r '.availableFiles[]' dist/playlist.json)

echo "Site is ready: version $(jq -r .version package.json), $listed tracks" | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
