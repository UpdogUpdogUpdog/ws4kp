#!/usr/bin/env bash
# Make the nova branch the current commit plus the files in .github/fork/nova, and push it.
#
#   update-nova.sh <remote>
set -euo pipefail

remote=$1
overlay=.github/fork/nova
git fetch -q "$remote" nova
parent=$(git rev-parse FETCH_HEAD)

GIT_INDEX_FILE=$(mktemp -u)
export GIT_INDEX_FILE
git read-tree HEAD
while IFS= read -r -d '' file; do
	path=${file#"$overlay"/}
	# if upstream renames the logo, the copy here would no longer replace anything
	if ! git cat-file -e "HEAD:$path" 2>/dev/null; then
		echo "::error::$path no longer exists upstream, so $file replaces nothing. Rename it to match."
		exit 1
	fi
	git update-index --cacheinfo "100644,$(git rev-parse "HEAD:$file"),$path"
done < <(git ls-tree -r -z --name-only HEAD -- "$overlay")
tree=$(git write-tree)

if [ "$tree" = "$(git rev-parse "$parent^{tree}")" ]; then
	echo "nova is unchanged."
	exit 0
fi
commit=$(git commit-tree "$tree" -p "$parent" -p HEAD -m "Update nova to $(git rev-parse --short HEAD)")
git push "$remote" "$commit:refs/heads/nova"
