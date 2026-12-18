# Updating Manyfold Solo

## Determining the upstream version

Read `images.manyfold.source.dockerTag` in `startos/manifest/index.ts`. Compare it with the stable release from `gh release view -R manyfold3d/manyfold --json tagName -q .tagName`.

## Applying the bump

Remove the leading `v` for the container tag. Run `docker buildx imagetools inspect ghcr.io/manyfold3d/manyfold-solo:TAG`. Confirm the index has both linux/amd64 and linux/arm64. In the same field, replace the tag and index digest together using `ghcr.io/manyfold3d/manyfold-solo:TAG@sha256:DIGEST`. Keep the Solo variant. The upstream application source is at `https://github.com/manyfold3d/manyfold/tree/vTAG`.
