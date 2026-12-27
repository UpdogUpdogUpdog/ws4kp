#!/usr/bin/env bash
# Merge an upstream commit into the current branch without ever stopping on a conflict.
#
#   sync-upstream.sh <upstream-commit>
#
# - .github/workflows always stays exactly as it is in this fork. Besides being ours, GitHub rejects any
#   push from a workflow's own token that changes a workflow file, which used to break the nightly sync.
# - Everything else is a normal merge, so edits made in this fork survive. Where both sides changed the
#   same lines, upstream's version of that file is used and the file is listed in the merge commit.
set -euo pipefail

upstream=$(git rev-parse --verify "$1^{commit}")
summary=${GITHUB_STEP_SUMMARY:-/dev/null}

if git merge-base --is-ancestor "$upstream" HEAD; then
	echo "Already up to date with upstream." | tee -a "$summary"
	exit 0
fi

# exits non-zero on conflicts, which are resolved below
git merge --no-ff --no-commit "$upstream" || true
# anything other than a merge in progress is a real failure, not a conflict
git rev-parse --verify --quiet MERGE_HEAD >/dev/null

# the fork's workflows, exactly
git rm -r -q -f --ignore-unmatch -- .github/workflows
git checkout HEAD -- .github/workflows

overridden=()
while IFS= read -r -d '' file; do
	overridden+=("$file")
	if git cat-file -e "$upstream:$file" 2>/dev/null; then
		git checkout "$upstream" -- "$file"
	else
		git rm -q -f -- "$file"
	fi
done < <(git diff --name-only --diff-filter=U -z)

message="Merge upstream $(git show "$upstream:package.json" | jq -r .version) (${upstream:0:7})"
if [ ${#overridden[@]} -gt 0 ]; then
	list=$(printf -- '- %s\n' "${overridden[@]}")
	message+=$'\n\nConflicts resolved with the upstream version of:\n'"$list"
	echo "::warning::Conflicts were resolved with upstream's version of: ${overridden[*]}"
fi
git commit -q -m "$message"
echo "$message" | tee -a "$summary"
