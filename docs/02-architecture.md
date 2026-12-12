# Compiler architecture

## Implemented pipeline

![Rust source passes through admission, typed IR, and code generation to produce a Swift package.](diagrams/compiler/pipeline-dark.png)

1. [`rust-swift-frontend`](../crates/rust-swift-frontend/) uses `syn` to parse Rust and checks the [language matrix](04-language-matrix.md). Rejected constructs receive stable diagnostics.
2. [`rust-swift-ir`](../crates/rust-swift-ir/) represents the admitted program as typed intermediate data. The compiler can also emit a Compiler Semantic Graph.
3. [`rust-swift-codegen`](../crates/rust-swift-codegen/) generates Swift, with options for `@Observable`, `Codable`, and debugger source locations.
4. The emitted `Package.swift` and Swift sources build with Swift Package Manager or Xcode. The [library facade](../crates/rust-swift/) and [CLI](../crates/rust-swift-cli/) coordinate these stages.

## Workspace dependencies

![Cargo dependency graph for the seven local compiler crates. Arrows point from a crate to its dependency.](diagrams/compiler/workspace-dark.png)

The graph uses Cargo workspace metadata and includes only direct dependencies between local crates. The [diagram sources and refresh instructions](diagrams/compiler/) show how to regenerate both images.

## Repository map

| Path | Role |
|---|---|
| [`crates/`](../crates/) | Executable compiler workspace (frontend, IR, codegen, qualification, MCP, CLI) |
| [`Plugins/`](../Plugins/) | Native Swift Package Manager Build Tool Plugin (`RustSwiftPlugin`) |
| [`examples/`](../examples/) | Fully buildable consumer applications demonstrating Player, Peel Inspector, SPM Plugin, and SwiftUI models |
| [`.agents/project/contracts/`](../.agents/project/contracts/) | Normative semantic lowering contracts governing execution, data, arithmetic, ownership, and source mapping |
| [`docs/`](README.md) | Architecture specifications, RFCs, and [Platform Decision Matrix](08-platform-architecture-matrix.md) |
| [`records/`](../records/) | Telemetry logs: benchmarks (`benchmarks.jsonl`) and sync timings (`sync.jsonl`) |
| [`scripts/`](../scripts/) | Packaging, App Store Connect token generation, macOS notarization, and context verification gates |

### Workspace Crates

| Crate | Architectural Role | Responsibilities |
|---|---|---|
| **[`rust-swift`](../crates/rust-swift/)** | **Library facade** | Public `compile_file` / `check_source` API for agents, MCP, and mobile bridges. Depend on this crate rather than stage crates directly. |
| **[`rust-swift-frontend`](../crates/rust-swift-frontend/)** | Frontend & Admission Engine | `syn` AST parsing, Language Matrix policy enforcement, deterministic diagnostic emission (`E0001`..`E0015`). |
| **[`rust-swift-ir`](../crates/rust-swift-ir/)** | Semantic IR & CSG Projection | Target-neutral typed intermediate representation (`Module`, `Item`, `Type`, `Expr`), Compiler Semantic Graph (`rr-csg-0.1`). |
| **[`rust-swift-codegen`](../crates/rust-swift-codegen/)** | Swift Code Generator | Swift 5.9+ AST lowerer, SwiftUI view tree synthesizer, `@Observable` synthesis, `Codable` support, `#sourceLocation` directives, `Package.swift`. |
| **[`rust-swift-qualification`](../crates/rust-swift-qualification/)** | Qualification & Verification Harness | 16-suite differential runner, failure mutation injection, runtime parity benchmarks, CSG delta watcher sync engine, and epistemic proof verifier. |
| **[`rust-swift-mcp`](../crates/rust-swift-mcp/)** | Model Context Protocol Server | Native stdio JSON-RPC 2.0 server exposing `rust_swift_check`, `rust_swift_compile`, `rust_swift_proof`, and `rust_swift_explain`. |
| **[`rust-swift-cli`](../crates/rust-swift-cli/)** | Unified CLI | Thin CLI over the facade (`rust-swift`): `compile`, `check`, `diff-test`, `eval`, `bench`, `proof`, `sync`, `mcp`, `manifest`. |

## Original proposal

The notes below describe the October 2026 design proposal. See the implemented pipeline above for the current frontend and crate layout.

### Pipeline

Pinned Rust frontend -\> typed source and control-flow facts -\> target-neutral semantic IR -\> lowering -\> Swift AST/emitter -\> swiftc -\> qualification.

### Frontend choice

Prototype a pinned rustc driver for type resolution, trait selection, and macro expansion. Treat rustc internals as unstable. Keep a small independent fixture parser only for exploratory spikes, not as the authoritative compiler.

### Semantic IR

Represent typed values, source spans, ownership and regions, effects, control flow, drop obligations, integer modes, string units, and resolved calls. Preserve provenance for diagnostics.

### Backend

Generate deterministic Swift modules with explicit namespacing, stable file ordering, runtime imports only when required, and a source-to-generated symbol map.

### Runtime

Introduce compatibility shims only for mismatched semantics. Version and test each shim independently; prefer native Swift where equivalence is established.

### Reproducibility

Pin rustc and Swift toolchains, platform triple, feature flags, Unicode versions where relevant, build mode, and compiler revision in a manifest.

## Credits

The `rust-swift` compiler was conceived and architected by **[Zach Shallbetter](https://github.com/zachshallbetter)** as part of the **[Reflective Rust](https://github.com/zachshallbetter/reflective-rust)** high-assurance systems ecosystem.

### Foundational technologies
- **[Reflective Rust](https://github.com/zachshallbetter/reflective-rust)**: Compiler Semantic Graph (`reflective-rust-csg`) specifications, semantic interaction contracts (`reflective-rust-protocol`), and epistemic verification methodologies.
- **`syn` & `quote`**: Rust AST parsing and token manipulation foundations.
- **The Swift Project & Apple Developer Tools**: Native Swift value type semantics, Swift Observation framework, Swift Package Manager, and the App Store Connect APIs.
- **Formal Project Bootstrap**: Epistemic integrity governance, Four-Tier Claim Taxonomy, and "Gates That Cannot Fail" qualification architecture.
