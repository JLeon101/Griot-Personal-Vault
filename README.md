# Griot: How a Self-Auditing Artificial Neural Network Functions

> A technical walkthrough of a personal knowledge vault built on plain Markdown: PARA + hub organization, a two-agent automation pipeline, citation-backed claims, and a git-backed audit trail. Total runtime cost: $0.

This repository documents an "artificial neural network" (second brain) system: a knowledge base where raw input (video transcripts, articles, course notes, books) is converted into linked, verifiable knowledge by a defined pipeline. It is built like a production system, with a single source of truth, change control, scheduled health checks, and versioned backup. Every factual claim in the vault traces back to a verbatim quote in a source note, and every change is logged.

The vault itself is called **Griot**. It lives as a plain folder synced by Box Drive (`C:\Users\jleon\Box\Griot`) and is versioned against the private repo `JLeon101/Griot`; this repository (`JLeon101/Griot-Personal-Vault`) is its public-facing documentation.

* **Introduction**: What the vault is, the design constraints, and the methods it was built from.
* **Architecture**: The stack, the data flow, the two layers of truth (audit log vs git), and the two-phase bridge for remote changes.
* **Organization**: PARA folders, the Source/Topic/Argument taxonomy, hubs, Bases dashboards, and the Bookshelf.
* **Automation**: The two AI agents, the local runtime, guardrails, and the append-only audit log.
* **Reference**: Folder map, note types, front-matter schema, and the link/citation grammar.

## What's in the vault

* **1 plain-Markdown vault**: every note is a text file. No database, no lock-in, clean git diffs.
* **2 AI agents on a free runtime**: one processes sources, one audits the vault. Both run from the free Antigravity CLI (`agy`), no paid subscriptions.
* **54 enabled plugins in six functional layers**: grouped by the job each does (linking, search, dashboards, consolidation, writing, visualization labs), each assigned a tier: always-on, on-demand, or benched. Full inventory in the vault's `Plugin_Stack.md`.
* **9 saved Bases files**: query dashboards over note metadata (topic rollup, reading list, arguments board, certification objectives, timeline, library card wall, bookshelf, and more).
* **3 hard governance rules**: born-linked notes, cited claims only, append-only audit log.
* **1 external offline layer (Project NOMAD)**: a self-hosted offline server (Ollama + Kiwix RAG + dashboard) documented inside the vault but never contained by it.
* **$0/month**: editor, Box sync, private git remote, agent runtime, and plugins all run on free tiers.

## How to read this repo

Start with [Introduction](docs/introduction.md) for the what and why, then [Architecture](docs/architecture.md) and [Organization](docs/organization.md) for how it works. [Automation](docs/automation.md) covers how it runs day to day, and [Reference](docs/reference.md) holds the schemas and inventory. Each page stands alone, so jumping straight to a topic works too.

> **Note**: This repository explains the system. It is not a template or a how-to guide, and it contains none of the vault's actual content; the vault itself stays private and syncs separately.

## Documentation

### Get Started

* [Introduction](docs/introduction.md)

### Explanation

* [Architecture](docs/architecture.md)
* [Organization](docs/organization.md)
* [Automation](docs/automation.md)

### Reference

* [Reference](docs/reference.md)
* [Vault weekly sync](docs/vault-weekly.md) — auto-generated every Saturday at midnight from the vault's git history (script: [scripts/weekly-sync.ps1](scripts/weekly-sync.ps1))
