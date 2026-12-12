# Compiler diagrams

[Pipeline](pipeline-dark.png) shows the order in which Rust source becomes a Swift package. Its [graph](pipeline.graph.json) is maintained alongside the [architecture notes](../../02-architecture.md#implemented-pipeline).

[Workspace dependencies](workspace-dark.png) shows direct dependencies between local compiler crates. The [graph script](workspace-graph.py) reads Cargo metadata and omits external crates. The committed graph uses the [workspace manifest at `749ab30`](https://github.com/zachshallbetter/rust-swift/blob/749ab3054e923756de0acafe39b61e6c4a38ea57/Cargo.toml). Its arrows point from each crate to its dependency.

## Refresh

Use [Projections v0.5.0](https://github.com/githubnext/projections/releases/tag/v0.5.0), Cargo, and Python 3. Run from the root of a disposable checkout. The projection definitions live here so refreshing a README diagram does not change the repo's CI configuration.

```sh
mkdir -p .github/projections/compiler-pipeline .github/projections/workspace-crates
cp docs/diagrams/compiler/compiler-pipeline.projection.json .github/projections/compiler-pipeline/projection.json
cp docs/diagrams/compiler/workspace-crates.projection.json .github/projections/workspace-crates/projection.json

output=$(mktemp -d)
python3 docs/diagrams/compiler/workspace-graph.py > "$output/workspace.json"
projections show --from docs/diagrams/compiler/pipeline.graph.json -p compiler-pipeline \
  --theme dark --width 520 --height 750 --png "$output/pipeline-dark.png"
projections show --from "$output/workspace.json" -p workspace-crates \
  --theme dark --width 780 --height 1050 --png "$output/workspace-dark.png"
```

Check both images before replacing the committed PNGs.

## SwiftPM plugin

The [build tool plugin diagram](swiftpm-plugin-dark.png) follows a Rust file through the [demo Swift target](../../../examples/PluginDemoApp/Package.swift) and the [plugin's build command](../../../Plugins/RustSwiftPlugin/plugin.swift). From the root of a disposable checkout, render the [graph](swiftpm-plugin.graph.json) with:

```sh
mkdir -p .github/projections/swiftpm-plugin
cp docs/diagrams/compiler/swiftpm-plugin.projection.json .github/projections/swiftpm-plugin/projection.json
output=$(mktemp -d)
projections show --from docs/diagrams/compiler/swiftpm-plugin.graph.json -p swiftpm-plugin \
  --theme dark --width 520 --height 750 --png "$output/swiftpm-plugin-dark.png"
```

## Recompilation and verification

The [static overview](recompile-dark.png) shows how one Rust module feeds an app and the [qualification harness](../../05-validation.md). The [animated README trace](../trace/README.md) shows one measured input going through both paths. The overview’s [graph](recompile.graph.json) distinguishes the app's Swift package from the Rust reference used in verification. To refresh it:

```sh
mkdir -p .github/projections/recompile
cp docs/diagrams/compiler/recompile.projection.json .github/projections/recompile/projection.json
output=$(mktemp -d)
projections show --from docs/diagrams/compiler/recompile.graph.json -p recompile \
  --theme dark --width 520 --height 600 --png "$output/recompile-dark.png"
```
