# How to make a release

Push a version tag to publish a release. A push to `main` or a pull
request only runs CI.

## Steps

1. In `CHANGELOG.md`, write the section of the version and put the date
   in its title, for example `## v0.1.0 - 2026-12-15`. Merge that to `main`.
2. Tag that commit on `main` and push the tag.

   ```sh
   git tag -s v0.1.0 -m v0.1.0
   git push origin v0.1.0
   ```

3. Watch the `Release` workflow. It stops before it publishes if the tag
   is not on `main`, if a test fails, or if the changelog lacks a single
   dated entry with notes for the version.

## What the workflow publishes

- The image `ghcr.io/jpaiv/allostat:<version>`, for `amd64` and `arm64`.
  The install file uses the version tag.
- A release page with the section from the changelog and `install.yaml`,
  one file with the resource types, the access rules and the deployment
  of that version.

## The first release only

GitHub makes a new package private. After the first release, open the
package `allostat` on GitHub, go to its settings and make it public.
Until then nobody else can pull the image.

## If a release is wrong

Do not move a tag. Correct the problem and release the next version.
