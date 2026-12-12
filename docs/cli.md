# Install and use Rust to Swift

## Installation

### Install a release archive

Choose the archive and its `.sha256` file from the same [GitHub release](https://github.com/zachshallbetter/rust-swift/releases/latest).

| Platform | Archive |
| --- | --- |
| macOS, Apple silicon | `rust-swift-aarch64-apple-darwin.tar.gz` |
| macOS, Intel | `rust-swift-x86_64-apple-darwin.tar.gz` |
| Linux, x86-64 with glibc | `rust-swift-x86_64-unknown-linux-gnu.tar.gz` |

From the download directory, verify the archive before extracting it. This example uses Apple silicon. Set `target` to the matching value for your machine.

```bash
target=aarch64-apple-darwin
archive="rust-swift-$target.tar.gz"
shasum -a 256 -c "$archive.sha256" &&
  tar -xzf "$archive" &&
  "./rust-swift-$target/rust-swift" --version &&
  mkdir -p "$HOME/.local/bin" &&
  install -m 755 "rust-swift-$target/rust-swift" "$HOME/.local/bin/rust-swift"
```

Add `$HOME/.local/bin` to `PATH` to run `rust-swift` from any directory. On Linux, `sha256sum -c "$archive.sha256"` also verifies the download.

### Build from source

Use the Rust toolchain and the Cargo lockfile for the checkout you want to build.

```bash
git clone https://github.com/zachshallbetter/rust-swift.git
cd rust-swift
cargo install --locked --path crates/rust-swift-cli
```

## Commands

```bash
# Compile Rust file to standalone Swift package
rust-swift compile examples/fsm_example.rs -o build/GeneratedFSM --spm

# Pre-flight check returning structured JSON diagnostics
rust-swift check examples/fsm_example.rs --format json

# Generate SHA-256 proof receipt
rust-swift proof examples/fsm_example.rs -o proof-receipt.json

# Run continuous CSG delta synchronizer daemon
rust-swift sync --input-dir src --output-dir generated-swift --watch

# Launch Model Context Protocol stdio server
rust-swift mcp

# Run differential qualification harness
rust-swift diff-test

# Run mutation testing and failure injection gates
rust-swift eval

# Run throughput and runtime parity benchmarks
rust-swift bench
```

## Proof receipts

`rust-swift proof` records the compiler's invariant checks, source digest, and Compiler Semantic Graph digest in JSON. The receipt uses SHA-256. It has no signing key and does not constitute a machine-checked proof of the compiler. See [verification](05-validation.md) for the differential evidence.

## Incremental CSG Delta Synchronizer (`rust-swift sync`)

Synchronize Rust domain crates into generated Swift packages incrementally using Compiler Semantic Graph (CSG) AST hashing:

```bash
# One-shot delta compilation pass
rust-swift sync --input-dir src --output-dir generated-swift

# Continuous live watcher daemon (500ms polling)
rust-swift sync --input-dir src --output-dir generated-swift --watch --interval-ms 500
```

- **Semantic Invariant Elision**: Recomputes CSG digests and skips code generation if edits preserve semantic invariants (e.g. comment additions or whitespace formatting).
- **Persistent State**: Maintains `.rust-swift-sync-cache.json` across compiler runs.
- **Telemetry**: Records synchronization latency and delta actions to `records/sync.jsonl`.

## Model Context Protocol (MCP)

### Desktop & IDE MCP Configuration

Add `rust-swift` to your Claude Desktop configuration (`claude_desktop_config.json`), Cursor MCP settings, or agent environment:

```json
{
  "mcpServers": {
    "rust-swift": {
      "command": "rust-swift",
      "args": ["mcp"]
    }
  }
}
```

Or run the MCP server directly via cargo:
```bash
cargo run -p rust-swift-cli -- mcp
```

### Available MCP Tools

| Tool | Purpose | Key Parameters |
|---|---|---|
| **`rust_swift_check`** | Fast in-memory syntax & Language Matrix validation without touching disk | `source: string`, `codable?: bool`, `observable?: bool` |
| **`rust_swift_compile`** | Lowers Rust snippet into standalone Swift package source | `source: string`, `module_name?: string` |
| **`rust_swift_proof`** | Evaluates formal invariants and certifies an epistemic proof dossier | `source: string` |
| **`rust_swift_explain`** | Explains diagnostic codes (`E0001`..`E0015`) with auto-remediation guidance | `code: string` (e.g. `"E0001_UNSAFE_REJECTED"`) |

### Agent-Friendly Pre-flight Checks (`--format json`)

Check a Rust source file and capture structured diagnostics:

```bash
rust-swift check path/to/source.rs --format json
```

Output:
```json
{
  "status": "rejected",
  "file": "path/to/source.rs",
  "diagnostics": [
    {
      "code": "E0001_UNSAFE_REJECTED",
      "message": "Unsafe blocks and functions are rejected in v0.1",
      "file": "path/to/source.rs",
      "start_line": 12,
      "end_line": 14,
      "suggested_remedy": "Replace with safe Rust value semantics or indexing"
    }
  ]
}
```
