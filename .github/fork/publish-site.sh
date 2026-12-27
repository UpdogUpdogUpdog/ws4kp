#!/usr/bin/env bash
# Commit dist to the gh-pages branch and push it, unless the site is unchanged.
#
#   publish-site.sh <remote>
set -euo pipefail

remote=$1
git fetch -q "$remote" gh-pages
parent=$(git rev-parse FETCH_HEAD)

# build the commit in a separate index, so the checked out branch isn't touched
GIT_DIR=$(git rev-parse --absolute-git-dir)
GIT_INDEX_FILE=$(mktemp -u)
export GIT_DIR GIT_INDEX_FILE
git --work-tree=dist read-tree --empty
(cd dist && git --work-tree=. add -A -f .)
tree=$(git write-tree)

if [ "$tree" = "$(git rev-parse "$parent^{tree}")" ]; then
	echo "The site is unchanged, nothing to publish."
	exit 0
fi
commit=$(git commit-tree "$tree" -p "$parent" -m "deploy: $(git rev-parse HEAD)")
git push "$remote" "$commit:refs/heads/gh-pages"
