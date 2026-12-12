"""Write a Projections graph of the local crates and their direct dependencies."""

import json
import subprocess
from pathlib import Path


def main():
    root = Path(__file__).resolve().parents[3]
    metadata = subprocess.check_output(
        ["cargo", "metadata", "--locked", "--offline", "--no-deps", "--format-version", "1"],
        cwd=root,
    )
    workspace = json.loads(metadata)
    members = set(workspace["workspace_members"])
    crates = sorted(
        (crate for crate in workspace["packages"] if crate["id"] in members),
        key=lambda crate: crate["name"],
    )
    names = {crate["name"] for crate in crates}
    entities = [{"id": name, "kind": "crate", "label": name} for name in sorted(names)]
    links = sorted({
        (crate["name"], dep["name"])
        for crate in crates
        for dep in crate["dependencies"]
        if dep.get("path") and dep["name"] in names
    })
    relationships = [
        {"id": f"{source}:{target}", "kind": "depends-on", "from": source, "to": target}
        for source, target in links
    ]
    print(json.dumps({
        "protocolVersion": 0,
        "schema": "graph/v0",
        "entities": entities,
        "relationships": relationships,
    }, indent=2))


if __name__ == "__main__":
    main()
