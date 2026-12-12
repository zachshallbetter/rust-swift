# `rust-swift` Documentation Index

This directory contains the canonical architecture specifications, formal contracts, and governance standards for the `rust-swift` compiler workspace.

Start with the [installation and CLI guide](cli.md), the [examples](../examples/), or the [compiler architecture](02-architecture.md#implemented-pipeline). The [diagram index](diagrams/compiler/) has the pipeline and workspace graph sources.

---

## Part I: Compiler Architecture & Specifications

The core compiler design and platform strategy follow a sequential, canonical series:

| Document | Title | Purpose & Scope |
|---|---|---|
| **[`01-product-definition.md`](01-product-definition.md)** | Product Definition | Core value proposition, success criteria, non-goals, and operating modes. |
| **[`02-architecture.md`](02-architecture.md)** | Compiler Pipeline Architecture | End-to-end stage breakdown: `syn` parser $\to$ Semantic IR $\to$ Swift AST $\to$ SPM generator. |
| **[`03-semantic-contract.md`](03-semantic-contract.md)** | Semantic Lowering Contract | Normative invariants governing memory safety, arithmetic modes, and FSM transition totality. |
| **[`04-language-matrix.md`](04-language-matrix.md)** | Language Matrix & Boundary | Admitted Rust grammar boundary and deterministic diagnostic codes (`E0001`–`E0015`). |
| **[`05-validation.md`](05-validation.md)** | Qualification & Differential Harness | 16-suite differential test harness, failure mutation injection, and assertion counts ($\ge 20$). |
| **[`06-implementation-plan.md`](06-implementation-plan.md)** | Implementation Plan | Phased delivery roadmap, crate boundaries, and verification milestones. |
| **[`07-rfc.md`](07-rfc.md)** | Zero-FFI Source Translation RFC | Foundational RFC establishing pure ahead-of-time source-to-source translation without C-ABI wrappers. |
| **[`08-platform-architecture-matrix.md`](08-platform-architecture-matrix.md)** | Multi-Platform Architecture Decision Matrix | Comparative evaluation across **iOS, macOS, tvOS, watchOS, visionOS, and Android** vs. UniFFI, egui, and Tauri. |
| **[`09-apple-ecosystem-capabilities-and-kits.md`](09-apple-ecosystem-capabilities-and-kits.md)** | Apple Ecosystem Capabilities & Kits | In-depth architecture covering Apple signing identities, sandbox/entitlements, and system frameworks (AppKit, FSKit, RealityKit, WidgetKit, FileProvider). |

---

## Contributing and verification

See the [contribution guide](../CONTRIBUTING.md) for development checks, release conventions, and the repository workflow. The [validation guide](05-validation.md) describes the evidence behind the compiler’s supported subset.
