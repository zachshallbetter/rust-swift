# Recompile one player transition

The [player example](https://github.com/zachshallbetter/rust-swift/blob/a829bf8fd34709d6e06d6b1f35eca52c9e6e265a/examples/fsm_example.rs) runs `Standing + Move` through the original Rust function and the Swift function emitted by `rust-swift`. Each returns `Running`. The [captured results](trace.json) drive the labels in the animation. The timing illustrates the data flow and is independent of compiler or app performance.

## Check the result

Run from the root of a checkout with `rustc`, `rust-swift`, Swift, and jq available.

```sh
output=$(mktemp -d)
cp examples/fsm_example.rs "$output/rust-main.rs"
cat >> "$output/rust-main.rs" <<'EOF'

fn main() {
    let actual = update_player(PlayerState::Standing, PlayerAction::Move);
    let name = match actual {
        PlayerState::Standing => "Standing",
        PlayerState::Running => "Running",
        PlayerState::Jumping => "Jumping",
        PlayerState::Falling => "Falling",
    };
    println!("{name}");
}
EOF
rustc --edition=2021 "$output/rust-main.rs" -o "$output/rust-trace"
rust-swift compile examples/fsm_example.rs -o "$output/GeneratedFSM" --spm
cp "$output/GeneratedFSM/Sources/fsm_example/fsm_example.swift" "$output/swift-main.swift"
printf '\nprint(update_player(.Standing, .Move).rawValue)\n' >> "$output/swift-main.swift"
rust_result=$("$output/rust-trace")
swift_result=$(swift "$output/swift-main.swift")
test "$rust_result" = Running && test "$rust_result" = "$swift_result"
jq -n --arg rust "$rust_result" --arg swift "$swift_result" \
  '{state:"Standing", action:"Move", rust:$rust, swift:$swift}' > "$output/trace.json"
```

## Render the animation

On macOS, with FFmpeg installed, use the captured JSON from that run or the committed [trace.json](trace.json).

```sh
render=$(mktemp -d)
swift docs/diagrams/trace/render.swift docs/diagrams/trace/trace.json "$render"
ffmpeg -loglevel error -framerate 12 -i "$render/frames/%03d.png" \
  -vf format=rgba -plays 1 -f apng "$render/trace.png"
```

The animation and the final still are rendered at twice the 520 px README display width for sharper labels. The renderer writes `trace-still.png` from the final frame. The README uses it when reduced motion is requested.
