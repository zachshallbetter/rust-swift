# Rust to Swift resolves the selected release tag

The resolve-tag job joins the release workflow and feeds both build and publish. The [source comparison](https://github.com/zachshallbetter/rust-swift/compare/1b499e358b0beddf2dfa23ab0d85833a93ab5525...5a561f854e1c481f0852d4bcf03ff00f3c5abe4e) is pinned to the revisions recorded in [comparison.json](comparison.json).

## Replay

With [Projections v0.5.0](https://github.com/githubnext/projections/releases/tag/v0.5.0), jq, and FFmpeg installed, run from this directory. The same saved comparison drives the still and the animation.

```sh
output=$(mktemp -d)
projections show --from comparison.json --theme dark --width 520 --height 620 --png "$output/still-dark.png"
projections show --from comparison.json --theme dark --frames "$output/frames" --fps 8 --width 520 --height 620
jq -r '.frames | (.[] | "file \(.file)\nduration \(.durationMs / 1000)"), ("file \(.[-1].file)")' \
  "$output/frames/frames.json" > "$output/frames/frames.txt"
ffmpeg -loglevel error -f concat -i "$output/frames/frames.txt" -vf format=rgba \
  -fps_mode vfr -plays 0 -f apng "$output/change-dark.png"
```

For a new change, copy [the definition](projection.json) to `.github/projections/release-trial/projection.json` in a disposable checkout. From that checkout, run `projections compare BEFORE..AFTER -p release-trial --definition-revision working-tree --output comparison.json` and replay the new comparison with the commands above.
