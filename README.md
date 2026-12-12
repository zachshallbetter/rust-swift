# Rust to Swift Compiler

[![Release](https://img.shields.io/github/v/release/zachshallbetter/rust-swift)](https://github.com/zachshallbetter/rust-swift/releases/latest)
[![CI](https://github.com/zachshallbetter/rust-swift/actions/workflows/ci.yml/badge.svg)](https://github.com/zachshallbetter/rust-swift/actions/workflows/ci.yml)
[![License: MIT OR Apache-2.0](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue.svg)](#license)

Keep your domain logic in Rust and ship it as Swift. Rust to Swift compiles a supported subset of Rust into a standalone Swift package you can import into an app, build with Swift Package Manager, and debug in Xcode. The generated package runs without a Rust library or C FFI.

[Install](docs/cli.md#installation) · [Examples](examples/) · [Language matrix](docs/04-language-matrix.md) · [Documentation](docs/)

## Why recompile Rust to Swift?

If your scoring rules, state machine, or data model already work in Rust, you can keep that code as the source for your Swift app. The compiler emits Swift source you can import and step through in Xcode. The app ships without a Rust library or a C bridge.

<picture>
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/diagrams/trace/trace-still.png">
  <img width="520" alt="Standing plus Move returns Running in both Rust and generated Swift. The Swift app imports the generated package." src="docs/diagrams/trace/trace.png">
</picture>

[Still image](docs/diagrams/trace/trace-still.png) · [Trace source and replay](docs/diagrams/trace/README.md)

This example checks one transition. The [qualification harness](docs/05-validation.md) runs broader fixtures against the Rust reference and generated Swift.

## See the generated Swift

This scoring function from the [Rust example](examples/fsm_example.rs) keeps the same 32-bit wrapping arithmetic in the [generated Swift](examples/GeneratedFSM/Sources/fsm_example/fsm_example.swift).

**Rust**

```rust
pub fn calculate_score(base: i32, multiplier: i32, bonus: i32) -> i32 {
    let subtotal = base.wrapping_mul(multiplier);
    subtotal.wrapping_add(bonus)
}
```

**Generated Swift**

```swift
public func calculate_score(_ base: Int32, _ multiplier: Int32, _ bonus: Int32) -> Int32 {
    let subtotal = (base &* multiplier)
    return (subtotal &+ bonus)
}
```

<details>
<summary>Trace the player state machine</summary>

The [player example](examples/fsm_example.rs) defines four states in Rust. The [generated Swift](examples/GeneratedFSM/Sources/fsm_example/fsm_example.swift) implements the same transitions for the app to call.

```mermaid
stateDiagram-v2
    direction TB
    Standing --> Running: Move
    Running --> Standing: Stop
    Standing --> Jumping: Jump
    Running --> Jumping: Jump
    Jumping --> Standing: Land
    Jumping --> Falling: Stop
    Falling --> Standing: Land
```

Any state and action pair that has no arrow leaves the player in the same state. For a walkthrough, follow `Move → Jump → Stop → Land` from Standing back to Standing.

</details>

## Quick start

[Download a release archive](https://github.com/zachshallbetter/rust-swift/releases/latest) for macOS or Linux, or [install from source](docs/cli.md#build-from-source). With `rust-swift` and Swift 5.9 or later available, run this from a clone of the repository:

```sh
rust-swift compile examples/fsm_example.rs -o build/GeneratedFSM --spm
swift build --package-path build/GeneratedFSM
```

- [Rust input](examples/fsm_example.rs) · [Generated package](examples/GeneratedFSM/)
- [SwiftUI observation example](examples/SwiftUIDemoApp/) · [SwiftPM build tool plugin](examples/PluginDemoApp/)

## Architecture pipeline

<img width="520" alt="Rust source goes through parsing and admission, typed semantic IR, and Swift code generation to produce a Swift package." src="docs/diagrams/compiler/pipeline-dark.png">

The frontend checks whether Rust code is admitted. The IR preserves the information needed to generate Swift, and the backend writes the Swift source and package manifest. [Pipeline stages and workspace crate graph](docs/02-architecture.md#implemented-pipeline) · [Diagram sources and refresh commands](docs/diagrams/compiler/)

## When to use it

- **Share domain logic with an Apple app.** State machines, integer arithmetic, structs, enums, and collection transformations are good starting points. The output is Swift source you can read and step through.
- **Check the boundary first.** Raw pointers, `unsafe`, and dynamic trait objects are rejected with structured diagnostics. Run `rust-swift check path/to/source.rs --format json` before migrating a module. The [language matrix](docs/04-language-matrix.md) lists the supported constructs and diagnostics.
- **Regenerate during app builds.** Use the [SwiftPM build tool plugin](examples/PluginDemoApp/) when Rust files live inside a Swift target and you want `swift build` or Xcode to generate the Swift automatically. Keep the compiler available to the build. Use the CLI quick start when you want a separate generated package.

## Verification

The qualification harness compares Rust and generated Swift on the same inputs. [Verification commands and suites](docs/05-validation.md) · [Release workflow trial](docs/diagrams/release-workflow-trial.md)

### Release workflow change

In the release workflow, `resolve-tag` gives build and publish the same Git tag.

<picture>
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/diagrams/animated/still-dark.png">
  <img width="520" alt="The resolve-tag job joins the release workflow and feeds both build and publish." src="docs/diagrams/animated/change-dark.png">
</picture>

[Still image](docs/diagrams/animated/still-dark.png) · [Source comparison and replay](docs/diagrams/animated/README.md) · [GitHub Next’s Projections](https://github.com/githubnext/projections)

## More ways to use it

The [CLI guide](docs/cli.md) covers proof receipts, incremental compilation, and MCP. The [platform architecture matrix](docs/08-platform-architecture-matrix.md) compares this compiler with other approaches for Apple and Android projects.

## Credits

Rust to Swift was conceived and architected by Zach Shallbetter as part of [Reflective Rust](https://github.com/zachshallbetter/reflective-rust). See the [architecture notes](docs/02-architecture.md#credits) for dependencies and attribution.

## License

This project is licensed under either of:
- Apache License, Version 2.0 ([`LICENSE-APACHE`](LICENSE-APACHE) or http://www.apache.org/licenses/LICENSE-2.0)
- MIT License ([`LICENSE-MIT`](LICENSE-MIT) or http://opensource.org/licenses/MIT)

at your option.
