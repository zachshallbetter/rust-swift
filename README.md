# Rust to Swift Compiler

[![Release](https://img.shields.io/github/v/release/zachshallbetter/rust-swift)](https://github.com/zachshallbetter/rust-swift/releases/latest)
[![CI](https://github.com/zachshallbetter/rust-swift/actions/workflows/ci.yml/badge.svg)](https://github.com/zachshallbetter/rust-swift/actions/workflows/ci.yml)
[![License: MIT OR Apache-2.0](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue.svg)](#license)

Rust to Swift translates an admitted subset of Rust into standalone Swift packages. The generated code builds with Swift Package Manager or Xcode without C FFI. Start with a finite state machine, value types, or integer-heavy domain logic.

[Install](docs/cli.md#installation) · [Examples](examples/) · [Language matrix](docs/04-language-matrix.md) · [Documentation](docs/)

## Release workflow change

In the release workflow, `resolve-tag` gives build and publish the same Git tag.

<picture>
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/diagrams/animated/still-dark.png">
  <img alt="The resolve-tag job joins the release workflow and feeds both build and publish." src="docs/diagrams/animated/change-dark.png">
</picture>

[Still image](docs/diagrams/animated/still-dark.png) · [Source comparison and replay](docs/diagrams/animated/README.md) · [GitHub Next’s Projections](https://github.com/githubnext/projections)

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

## What you can translate

Use the [language matrix](docs/04-language-matrix.md) for supported constructs, example lowerings, and diagnostic codes. Run `rust-swift check path/to/source.rs --format json` to check a file before compiling it.

## Verification

The qualification harness compares Rust and generated Swift on the same inputs. [Verification commands and suites](docs/05-validation.md) · [Release workflow trial](docs/diagrams/release-workflow-trial.md)

## More ways to use it

The [CLI guide](docs/cli.md) covers proof receipts, incremental compilation, and MCP. The [platform architecture matrix](docs/08-platform-architecture-matrix.md) compares this compiler with other approaches for Apple and Android projects.

## Credits

Rust to Swift was conceived and architected by Zach Shallbetter as part of [Reflective Rust](https://github.com/zachshallbetter/reflective-rust). See the [architecture notes](docs/02-architecture.md#credits) for dependencies and attribution.

## License

This project is licensed under either of:
- Apache License, Version 2.0 ([`LICENSE-APACHE`](LICENSE-APACHE) or http://www.apache.org/licenses/LICENSE-2.0)
- MIT License ([`LICENSE-MIT`](LICENSE-MIT) or http://opensource.org/licenses/MIT)

at your option.
