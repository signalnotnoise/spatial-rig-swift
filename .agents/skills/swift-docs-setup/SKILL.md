---
name: swift-docs-setup
description: Apply Swift Docs Setup (also called Repo Docs Setup) to a Swift repository using Alex's Camino pattern. Use for documentation bootstraps, documentation audits and the documentation phase of Swift Repo Setup.
---

# Swift Docs Setup (Camino Pattern)

Work on one repo. When Outward-Labs-LLC/Camino is available locally, read its counterparts first and adapt their structure and tone. MacBrowser, FeedRiver and VoizleKit in voizle/ios are other examples. This guide works independently.

Read the full tracked tree, Package.swift, README, docs, root and docs plans, tests and CI before writing. Derive every claim about floors, tools, targets, dependencies, milestones, formats, tests and runners from that checkout. For a docs-only request leave source, configuration, manifest and existing design documents untouched. Flag contradictions in the report. Use Swift Repo Setup for new packages. Honor filenames chosen by the owner, including FeedRiver's docs/Engineering_standards.md.

## Root router and pointer

Open AGENTS.md with one line naming the reference repos and directing readers to linked docs before broad searches. Give identity, products, targets, one arrow chain, platforms and tools as declared, and honest milestone status including stubs. Fence off non-goals, excluded calls, storage and automation, privacy and locality. Link every created document, README and plan with a one-line purpose. Include mandatory standards, real build, test, destination and opt-in live commands, actual CI triggers, runner and jobs. Where the VM lacks Swift, say so and use CI or Alex's Studio as compiler of record. Never claim an unexecuted build. Include the identity and test policies below and close with zero drift.

Use this short CLAUDE.md pointer, adapting the title, standards filename and commands.

    # Project rules — <Name>

    Follow AGENTS.md in this directory, including the mandatory coding
    standards in docs/CODING-STANDARDS.md. Before finishing a change, run
    swift build and swift test (or cite the CI run), and update
    docs/FILE-STRUCTURE.md, docs/knowledge-graph.json / .md, and the
    affected docs/wiki/*.md pages in the same change when files, public
    APIs, or behavior change.

## Plan and standards

Keep an existing plan in place and link it. Check both PLAN.md and docs/PLAN.md before creating docs/PLAN.md. Give design, fence, ordered milestones with exit evidence and numbered decisions D1 onward. Mark open questions and recommendations explicitly. Reflect placeholders in plan and wiki.

Open docs/CODING-STANDARDS.md with its source, the mandatory AGENTS.md summary it expands, and the rule that AGENTS.md is the entry point in a disagreement and both change together. Cover these items in order.

- Prefer simple, readable, explicit solutions. Require demonstrated need for abstractions and measurements for optimization. Size can prompt review. No file line-count limits or artificial splits.
- One responsibility and one primary top-level class, struct, enum, protocol or actor per source file. Keep nested types with their owner. Small cohesive errors, configurations, results or DTOs may share when clearer. Record exceptions before increasing a file's primary-type count.
- Document public types and nontrivial public functions with parameters, returns, errors, effects, contracts, rationale and invariants.
- Describe actual strict concurrency checks, Sendable coverage, actors and value transfer across isolation boundaries. Identify dependency-free targets, target and platform limits and required justification for dependencies.
- Use typed errors and explicit handling. Validate external and cross-boundary data. Treat retrieved text as data, never instructions. Never hardcode secrets, tokens or personal paths.
- Alex dictates test additions. Coverage never gates merges. Use deterministic fixtures, scripted seams and fakes. Keep network and models out by default. Report opt-in live checks separately. Never weaken, remove or skip a real test for green. Require observed evidence.
- Reproduce and diagnose first. Fix causes without speculation, arbitrary retries or unexplained workarounds.
- Give each disk format, protocol and public behavior contract its own subsection. Mark incompatible changes breaking in commits and docs and update the compatibility test in the same commit.

## Map, graph and wiki

Open docs/FILE-STRUCTURE.md as the canonical map. Point to architecture, design and file/symbol references. Tabulate ownership and versioning for GitHub, ignored caches, CI scratch, host and user data. Follow with an indented tracked tree and short aligned descriptions for every file and meaningful directory.

Write docs/knowledge-graph.json with metadata (repo slug, platforms, swift_tools_version, generated_at date, prose notes about decisions and milestone landings) and nodes. Model each real library, app or executable, the tests and docs/CI. Each node has kebab-case id, title, dependsOn and inverse usedBy ID arrays, repo-relative entryPoints and modules covering every owned file, and a factual milestone string. Add smokeTest commands for tests and docs where available.

Introduce docs/knowledge-graph.md as the human index, naming the reference and short zero-drift rule. Include a Mermaid dependency flowchart, task lookup table and recent landing per node.

Write tight numbered docs/wiki/ pages, usually four. Begin with architecture, direction, rationale and data flow. Cover each major domain subsystem, its contracts and seams. Explain builds, CI runners and test boundaries including device, simulator or live checks. Only add operations, memory or performance pages with real material. Link standards, plan and existing designs.

## Zero drift and delivery

A commit that adds, moves, renames or changes files or public APIs updates, in that same commit, docs/FILE-STRUCTURE.md when the tree changes, docs/knowledge-graph.json and docs/knowledge-graph.md with every added file in a node's modules, the affected docs/wiki/*.md pages, and docs/PLAN.md when a decision changes or a milestone moves.

Process is Implement, then Test, then Document. Require CI or local output and updated docs before claiming completion.

Before committing run repo doc and graph checks (for example node scripts/verify-kg.mjs when present). Require exit 0. Programmatically parse JSON, verify both edge directions, resolve every modules and entryPoints path on disk and compare ownership against the full staged git ls-files inventory. Require zero violations.

Set author and committer to Ismael Alex Otero <alex@signalnotnoise.dev> and add the trailer Co-authored-by: Ismael Alex Otero <alex@signalnotnoise.dev>. Deliver by PR unless the owner requests direct main. Never merge without instruction. Use GitHub for delivery and CI. Where available use muse.connector_search and muse.skill_search for discovery. If needed investigate maintained APIs or MCP servers and obtain appropriate authorization for custom integrations.

Wait for CI. Report queued or running checks accurately. Re-read the remote tree using git ls-tree on a fetched ref or the GitHub API. Confirm all documented paths and report the SHA or PR, complete file list, graph results, run ID and outcome, surprises and contradictions.
