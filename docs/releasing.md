# How to make a release

[Release Please](https://github.com/googleapis/release-please) proposes
a version and updates the changelog in a PR. Only a signed tag starts
publication.

## Prepare the release

1. Squash changes into `main` with their [PR titles](../CONTRIBUTING.md#pull-request-titles).
   Release Please updates one release PR as changes land.
2. Review the notes in `CHANGELOG.md` and the version in
   `.release-please-manifest.json`. Fixes and dependencies bump the patch
   version. Features bump the minor version. Before 1.0, breaking changes
   also bump the minor version.
3. If GitHub asks, approve the CI runs for the bot PR. Merge the PR when
   the checks pass. Wait for CI on the merge commit.

## Sign and publish

Use the merge commit of the release PR, even if `main` has moved on.
For example, replace the PR number and version below with the ones
you reviewed. Use a signing key registered with GitHub.

```sh
pr=123
version=v0.2.0
git fetch --no-tags origin main
commit=$(gh pr view "$pr" --json mergeCommit --jq .mergeCommit.oid)
git merge-base --is-ancestor "$commit" origin/main &&
  git tag -s "$version" -m "$version" "$commit" &&
  git push origin "refs/tags/$version"
```

The `Release` workflow checks the signature, commit, version, tests and
dated notes. It publishes the Linux amd64 and arm64 images, checks the
image version and attaches `install.yaml` to the GitHub release.

Check that the image can be pulled without signing in. The install file
uses `ghcr.io/jpaiv/allostat` with the release tag.

## If a release fails

Keep the tag in place. Retry a failed job for a temporary error. For a
code change, fix the problem on `main` and release a new version.

The last job removes `autorelease: pending` from the merged PR so the
next release PR can open. If only that job failed, retry it after checking
the release page and image. If you abandon a version, remove the label
from its merged PR before preparing the fix.

## Repository settings

Use the PR title as the default squash commit title. The Release PR
workflow uses the repository token. GitHub must allow Actions to create
pull requests. The job never approves or merges a PR.
