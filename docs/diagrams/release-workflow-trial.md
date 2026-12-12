# Projections setup trial

A fresh Rust to Swift checkout at [`18d173e`](https://github.com/zachshallbetter/rust-swift/commit/18d173e725bacf3fb219a016eaf915fca1ea92ed) with Projections v0.5.0 and an empty cache produced a useful release workflow comparison in 8.7 seconds. This is one local trial. The timing excludes cloning and CLI installation.

| Step | Elapsed |
| --- | ---: |
| Discover 11 candidates | 0.12 s |
| Sweep recent changes | 3.56 s |
| Adopt the release map, reusing the sweep | 0.64 s |
| Export the first PNG and HTML | 4.38 s |

The release and CI workflow candidates had useful changes. Swift dependencies were quiet. Cargo and Rust public-API candidates required trust and were left out of this run. The release map shows [the change that adds `resolve-tag`](https://github.com/zachshallbetter/rust-swift/commit/5a561f854e1c481f0852d4bcf03ff00f3c5abe4e) and makes both build and publish wait for it. [Field feedback and discussion](https://github.com/githubnext/projections/issues/938#issuecomment-7644556148)

## Replay the release comparison

In a disposable checkout with Projections v0.5.0, copy the [trial definition](release-trial.projection.json) to `.github/projections/release-trial/projection.json`. Then run this from the checkout root.

```sh
output=$(mktemp -d)
projections compare 5a561f854e1c481f0852d4bcf03ff00f3c5abe4e^..5a561f854e1c481f0852d4bcf03ff00f3c5abe4e \
  -p release-trial --definition-revision working-tree --theme dark \
  --png "$output/release-workflow-dark.png"
```

The replay reads the workflow YAML at both Git revisions. It does not start a release.
