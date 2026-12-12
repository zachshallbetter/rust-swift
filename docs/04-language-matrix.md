Rust → Swift Compiler | Language Admission Matrix | 14 October 2026

## Implemented & Empirically Validated

The following constructs are admitted, lowered to standalone native Swift, and qualified through differential testing suites:

- **Functions & Control Flow**: Pure synchronous functions, local immutable and mutable bindings, `if`/`else`, `match` expressions, and `for`-in sequence loops.
- **Fixed-Width Arithmetic**: Integer types (`i8`..`i64`, `u8`..`u64`), boolean, checked operations, and explicit wrapping arithmetic (`wrapping_add`, `wrapping_sub`, `wrapping_mul` $\to$ `&+`, `&-`, `&*`).
- **Data Structures**:
  - Fieldless enums (`enum State: String, CaseIterable`).
  - Payload enums with associated values (`enum Event: Equatable, Hashable, Sendable`).
  - Structs (immutable value types and mutating methods via `mutating func`).
  - Tuples (native Swift tuples and `.0`, `.1` member indexing).
- **Dynamic Collections & Strings**:
  - Dynamic arrays (`Vec<T>` $\to$ `[T]`, `push` $\to$ `append`, `pop`, `clear`, `len` $\to$ `count`).
  - `Option<T>` and `Result<T, E>` monadic unwrapping and pattern matching.
  - UTF-8 strings (`String` and string slices), scalar preservation, and grapheme cluster handling.
- **Traits & Protocols**:
  - Trait declarations (`trait Foo`) lowered to Swift `protocol Foo`.
  - Default trait methods lowered to protocol extensions.
  - Conformance implementations (`impl Foo for Bar`) lowered to `extension Bar: Foo`.
- **System & Framework Integrations**:
  - Codable synthesis (`#[derive(Codable)]` on structs and enums).
  - SwiftUI `@Observable` class emission (`#[observable]` $\to$ `@Observable public final class`).
  - Declarative SwiftUI View synthesis (`#[view]` $\to$ native `struct Name: View { var body: some View { ... } }` with `@Bindable` and `@Binding`).
  - Native Swift Package Manager Build Tool Plugin (`rust-swift-spm-plugin` scanning `.rs` and compiling directly into `swift build` passes).
  - Formal Invariant Certification & Epistemic Proof Dossiers ([`rust-swift proof` recording invariant checks in `proof-receipt.json`](cli.md#proof-receipts)).
  - Incremental Compiler Semantic Graph (CSG) delta synchronizer and live watcher daemon (`rust-swift-sync`).
  - Contract assertions (`assert!`, `debug_assert!`, `assert_eq!`, `panic!` $\to$ `precondition`, `assert`, `fatalError`).
  - Debugger source mapping directives (`#sourceLocation(file:line:)`).
  - Swift Package Manager manifest generation (`Package.swift`, library products, test targets).

## Conditional / Next Phase

- Trait associated types and multi-parameter generic constraints.
- Owned resource disposal elaboration and deterministic cleanup boundaries.
- Specialized Apple system APIs and async runtime adapter bindings.

## Examples of Swift lowering

The compiler operates under a strict, formally specified admission boundary governed by normative contracts in [`.agents/project/contracts/`](../.agents/project/contracts/):

| Rust Construct | Lowering to Swift | Semantic Contract |
|---|---|---|
| `x.wrapping_add(y)` | `(x &+ y)` | Two's complement modulo word size ([`.agents/project/contracts/contract-execution.yaml`](../.agents/project/contracts/contract-execution.yaml)) |
| `x.wrapping_sub(y)` | `(x &- y)` | Two's complement modulo word size ([`.agents/project/contracts/contract-execution.yaml`](../.agents/project/contracts/contract-execution.yaml)) |
| `x.wrapping_mul(y)` | `(x &* y)` | Two's complement modulo word size ([`.agents/project/contracts/contract-execution.yaml`](../.agents/project/contracts/contract-execution.yaml)) |
| `x + y`, `x - y` | `(x + y)`, `(x - y)` | Checked arithmetic, traps deterministically on overflow |
| `enum State { ... }` | `enum State: String, CaseIterable, ...` | Fieldless enum case preservation |
| `enum Event { Move(i64, i64) }` | `enum Event: Equatable, Hashable, Sendable` | Payload enum with associated values |
| `struct State { ... }` | `struct State: Equatable, Hashable, Sendable` | Immutable or mutating value types |
| `impl Struct { fn method(...) }` | `extension Struct { func method(...) }` | Inherent methods & static initializers |
| `trait Describable { ... }` | `public protocol Describable { ... }` | Abstract interface protocol definition |
| `impl Describable for Item` | `extension Item: Describable { ... }` | Protocol conformance implementation |
| `for item in items { ... }` | `for item in items { ... }` | Sequence iteration ([`.agents/project/contracts/iteration-collections.yaml`](../.agents/project/contracts/iteration-collections.yaml)) |
| `Vec::new()`, `vec.push(x)` | `[]`, `vec.append(x)` | Dynamic collection lifecycle |
| `Option<T>`, `Result<T, E>` | `Optional<T>`, `Result<T, E>` | Monadic unwrapping and error propagation ([`.agents/project/contracts/data-semantics.yaml`](../.agents/project/contracts/data-semantics.yaml)) |
| `#[derive(Codable)]` | `: Codable` | Swift standard library JSON encoding/decoding |
| `#[bitflags] struct Flags` | `struct Flags: OptionSet, Sendable` | Bitmask sets and bitwise operator overloads (`\|`, `&`, `.contains()`) |
| `#[observable] struct Model` | `@Observable public final class Model` | Swift Observation framework model class |
| `&mut param` | `inout param` | Region ownership exclusivity ([`.agents/project/contracts/ownership-regions.yaml`](../.agents/project/contracts/ownership-regions.yaml)) |
| `assert!`, `debug_assert!` | `precondition`, `assert` | Runtime contract verification |
| Source locations | `#sourceLocation(file:line:)` | Debugger source mapping ([`.agents/project/contracts/source-mapping.yaml`](../.agents/project/contracts/source-mapping.yaml)) |

## Diagnostic rejection policy

Constructs outside the verified boundary are rejected at parse time with stable, actionable diagnostic codes:

| Code | Rejected Construct | Rationale & Remediation |
|---|---|---|
| **`E0001_UNSAFE_REJECTED`** | `unsafe { ... }`, `unsafe fn` | Violates deterministic memory safety guarantee. Replace with safe value semantics or indexing. |
| **`E0002_ASYNC_REJECTED`** | `async fn`, `.await` | Async is rejected by default. The compiler has an opt-in `--admit-async` path for its admitted structured concurrency subset. |
| **`E0003_RAW_POINTER_REJECTED`** | `*const T`, `*mut T` | Unbounded memory access cannot be qualified. Use standard references (`&T`, `&mut T`) or owned collections. |
| **`E0004_MACRO_REJECTED`** | Custom procedural/declarative macros | Macros obscure semantic graph projection. Pre-expand macros into explicit structs, enums, and functions. |
| **`E0005_DYNAMIC_DISPATCH_REJECTED`** | `dyn Trait`, `Box<dyn Trait>` | Dynamic vtables prevent compile-time qualification. Use monomorphic generics (`<T: Trait>`) or algebraic enums. |
| **`E0006_COMPLEX_TRAIT_REJECTED`** | Higher-Ranked Trait Bounds (`for<'a>`) | Trait complexity exceeds protocol synthesis boundary. Flatten trait bounds or define simple Swift-friendly protocols. |
| **`E0007_CLOSURE_BORROW_REJECTED`** | Escaping closures capturing mutable env | Differing capture semantics between Rust and Swift ARC. Pass captured state explicitly or capture by value. |
| **`E0008_UNSUPPORTED_TYPE_REJECTED`** | Unsupported stdlib types | Type lacks 1:1 Swift runtime semantic mapping. Use admitted primitives, tuples, structs, enums, Option, Result, String. |
| **`E0009_SYNTAX_ERROR`** | Malformed Rust syntax | Parse failure in `syn`. Fix grammar error. |
| **`E0010_ALIASED_MUTATION_REJECTED`** | Overlapping mutable borrows | Violates Swift Law of Exclusivity (`inout` access). Sequence mutations linearly; return updated state instead of simultaneous multi-aliasing. |
| **`E0011_UNSPECIALIZABLE_GENERIC_REJECTED`** | Unbounded generic parameters | Cannot monomorphize during code generation. Constrain generic types or specialize with concrete implementations. |
| **`E0012_INTERIOR_MUTABILITY_REJECTED`** | `Cell<T>`, `RefCell<T>`, `Mutex<T>` | Bypasses borrow checker at runtime. Use pure value semantics with `&mut self` on structs. |
| **`E0013_SHARED_REFERENCE_REJECTED`** | Escaping long-lived shared references | Rust lifetimes cannot be checked by Swift compiler. Use owned types (`String`, `Vec<T>`) or cloned values in structs. |
| **`E0014_CUSTOM_DROP_REJECTED`** | `impl Drop for T` | Swift ARC manages lifecycle; custom drop timings diverge. Provide explicit `.close()` or `.cleanup()` methods on the type. |
| **`E0015_INT128_UNSUPPORTED_REJECTED`** | `i128`, `u128` | Swift has no native 128-bit integer type. Use `i64`, `u64`, or a pair `(u64, u64)` representation. |

## Diagnostics Policy

Unsupported constructs produce stable diagnostic codes, source locations, semantic reason, and suggested alternatives; never emit misleading approximate Swift.
