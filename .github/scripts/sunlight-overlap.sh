#!/usr/bin/env bash
# After a merge of upstream into a Sunlight branch: which files that a
# Sunlight patch touches did upstream change in what was merged?
#
# Usage: sunlight-overlap.sh BASE SOURCE OUTPUT-FILE
#   BASE    the Sunlight branch's tip before the merge (next, next-full)
#   SOURCE  the upstream tip that was merged in (mainline-check*)
# Run inside a clone that has both; a blobless clone is enough, the few
# diffs shown are fetched on demand.
# Exit 0: OUTPUT-FILE holds what the model is shown. Exit 3: nothing
# overlaps, and the reason is on stdout as a line of Markdown.
#
# A merge that applied cleanly can still break a patch: upstream renames
# what the patch calls, changes the lines around it, or lands the same
# fix. `git merge-tree` reports only textual conflicts; this lists the
# places where both sides were at work, for a person to look at.
set -u
base=${1:?usage: sunlight-overlap.sh BASE SOURCE OUTPUT-FILE}
source=${2:?}
out=${3:?}
MAX_FILES=${MAX_FILES:-20}
MAX_UPSTREAM_COMMITS=${MAX_UPSTREAM_COMMITS:-12}
MAX_DIFF_BYTES=${MAX_DIFF_BYTES:-5000}
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

mb=$(git merge-base "$base" "$source") || { echo "sunlight-overlap: no merge base" >&2; exit 1; }

# Sunlight's patches: what the branch has that upstream does not. The
# sync's own merge commits are merges, and carry no change of their own.
git rev-list --no-merges "$source..$base" > "$tmp/patches"
if [ ! -s "$tmp/patches" ]; then
	echo "The branch carries no Sunlight patch over upstream."
	exit 3
fi
while read -r c; do
	git diff-tree --no-commit-id --name-only -r "$c" | sed "s|^|$c\t|"
done < "$tmp/patches" > "$tmp/patch-files"
cut -f2 "$tmp/patch-files" | sort -u > "$tmp/ours"
git diff --name-only "$mb" "$source" | sort -u > "$tmp/theirs"
comm -12 "$tmp/ours" "$tmp/theirs" > "$tmp/both"

n=$(wc -l < "$tmp/both")
if [ "$n" -eq 0 ]; then
	echo "Upstream changed $(wc -l < "$tmp/theirs") files in this merge; none of them is one of the $(wc -l < "$tmp/ours") files Sunlight's $(wc -l < "$tmp/patches") patches touch."
	exit 3
fi

{
	echo "Merged: $(git rev-list --count --no-merges "$mb..$source") upstream commits, $(wc -l < "$tmp/theirs") files changed."
	echo "Sunlight carries $(wc -l < "$tmp/patches") patches over $(wc -l < "$tmp/ours") files; upstream changed $n of those files."
	head -n "$MAX_FILES" "$tmp/both" | while read -r f; do
		echo
		echo "===== FILE: $f ====="
		echo "Sunlight patches that touch it:"
		awk -F'\t' -v f="$f" '$2 == f {print $1}' "$tmp/patch-files" | while read -r c; do
			git log -1 --format='  %h %s' "$c"
		done
		echo "Upstream commits in this merge that touch it:"
		git log --no-merges --format='  %h %s' -n "$MAX_UPSTREAM_COMMITS" "$mb..$source" -- "$f"
		echo "What upstream changed in it:"
		git diff -U2 "$mb" "$source" -- "$f" > "$tmp/diff"
		head -c "$MAX_DIFF_BYTES" "$tmp/diff"
		[ "$(wc -c < "$tmp/diff")" -le "$MAX_DIFF_BYTES" ] ||
			printf '\n(the diff continues; %s of %s bytes shown)\n' "$MAX_DIFF_BYTES" "$(wc -c < "$tmp/diff")"
		echo "What Sunlight's patches change in it:"
		git diff -U2 "$source" "$base" -- "$f" > "$tmp/diff"
		head -c "$MAX_DIFF_BYTES" "$tmp/diff"
		[ "$(wc -c < "$tmp/diff")" -le "$MAX_DIFF_BYTES" ] ||
			printf '\n(the diff continues; %s of %s bytes shown)\n' "$MAX_DIFF_BYTES" "$(wc -c < "$tmp/diff")"
	done
	[ "$n" -le "$MAX_FILES" ] || { echo; echo "(only the first $MAX_FILES of $n files are shown)"; }
} > "$out"
