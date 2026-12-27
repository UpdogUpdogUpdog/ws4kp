#!/usr/bin/env bash
# Copy the optional ws4kp-music tracks to where the build looks for them.
#
#   add-music.sh <ws4kp-music checkout>
#
# The build only lists tracks that sit directly in server/music, but ws4kp-music keeps them in one folder
# per album, so the albums are flattened here. New albums are picked up automatically.
set -euo pipefail

source=$1
target=server/music

# seasonal albums, left out so they don't play all year
seasonal='^(holiday.*|local +on the 13s)$'

mkdir -p "$target"
count=0
while IFS= read -r -d '' track; do
	album=$(basename "$(dirname "$track")")
	if [[ ${album,,} =~ $seasonal ]]; then continue; fi

	name=$(basename "$track" .mp3)
	# two albums can have a track with the same name
	if [ -e "$target/$name.mp3" ]; then name="$name ($album)"; fi
	cp "$track" "$target/$name.mp3"
	count=$((count + 1))
done < <(find "$source" -name '*.mp3' -not -path '*/.git/*' -print0 | sort -z)

echo "Added $count tracks"
[ "$count" -gt 0 ]
