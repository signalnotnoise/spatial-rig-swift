"""Check reciprocal edges and the complete Git index from the repository root."""
import json
from pathlib import Path
import subprocess
from collections import Counter

graph = json.loads(Path("docs/knowledge-graph.json").read_text())
nodes = {node["id"]: node for node in graph["nodes"]}
errors = []
if len(nodes) != len(graph["nodes"]):
    errors.append("duplicate node ID")
tracked = set(subprocess.check_output(["git", "ls-files", "-z"]).decode().split("\0")[:-1])
owners = Counter()
for name, node in nodes.items():
    for forward, reverse in (("dependsOn", "usedBy"), ("usedBy", "dependsOn")):
        for other in node[forward]:
            if other not in nodes or name not in nodes[other][reverse]:
                errors.append(f"{name} {forward} {other} lacks a reciprocal edge")
    owners.update(node["modules"])
    for path in node["modules"] + node["entryPoints"]:
        if path not in tracked or not Path(path).is_file():
            errors.append(f"{name} references missing or untracked {path}")
for path in sorted(tracked):
    if owners[path] != 1:
        errors.append(f"{path} has {owners[path]} owners")
for error in errors:
    print(error)
print(f"{len(nodes)} nodes, {len(tracked)} files, {len(errors)} violations")
raise SystemExit(bool(errors))
