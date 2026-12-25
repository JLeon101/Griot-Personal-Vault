# Introduction

## What this is

An artificial neural network is external memory: a place where raw material is captured now so it can be found, trusted, and reused later. This one is an Obsidian vault called Griot, which in practice is a folder of plain Markdown files with an editor and a link syntax on top. The editor is replaceable; the files are the actual system. If the app disappeared tomorrow, every note would still open in any text editor or IDE.

The interesting part is not the app, it is the operating model around the files:

* **Verifiable knowledge.** Every factual claim in a topic note cites the source note and block it came from. Uncited claims are flagged automatically.
* **Agent-assisted, human-governed.** Two AI agents handle the repetitive work: processing sources and auditing structure. Synthesis and planning are reserved for the human.
* **Change control.** A newest-first audit log records every change with a reason (new sections prepended after the header; existing entries are never rewritten), and git provides byte-level version history. Nothing mutates silently. Remote (AI chat) changes are additionally staged and approved before they ever touch the vault.
* **Zero cost.** Every component runs on a free tier, so the system has no recurring cost and no subscription dependency.

## Why those constraints

Plain Markdown is the same bet as keeping documentation in text files instead of a proprietary tool: it diffs cleanly, it outlives any vendor, and it lets git be the source of truth. The $0 constraint is deliberate as well. A system that depends on a paid runtime dies the day the card expires; this one has no such dependency, which also makes any piece of it safe to adopt elsewhere without a budget conversation.

## Where the design came from

The system is a deliberate hybrid of two public methods, compared dimension by dimension (organization paradigm, note anatomy, linking model, graph structure, automation role, maintenance cadence, tooling cost) before merging:

| Method | What it contributed |
|---|---|
| Zen van Riel's AI Knowledge Graph | PARA folder structure, hub-based graph, the born-linked rule, the two-agent pattern (process + audit) |
| Ilya Shabanov's Source/Topic/Argument (STA) system | The Source/Topic/Argument taxonomy, every-claim-cites-a-source, Bases dashboards instead of manually curated maps, human-only argument notes |

From the first method came the automation spine; from the second, the epistemics (how claims are provenanced) and the navigation model. Where they disagreed, the tie-breakers were mechanical: a newest-first log for narrative, git for proof.

## The managed-services framing

For readers from a managed services background, the mapping is direct. The vault is a knowledge base with change management. The audit agent is a scheduled health check, the way an RMM script flags drift. The staging area for remote changes is a change window: drafts land there, a human approves or denies, and a local agent applies and logs. Git is configuration backup with history. Front matter on each note is structured metadata, like custom fields on a configuration item. The point of the system matches the point of any documented environment: once something is written down with provenance, it never has to be re-derived from memory.

## Current deployment notes (as of December 2026)

* The vault folder was renamed from `second-brain` to **Griot** (Box folder, 2026-12-13); local path `C:\Users\jleon\Box\Griot`, git remote `JLeon101/Griot`.
* The local agent runtime is the free **Antigravity CLI (`agy`)**, which reads `AGENTS.md` from the vault root. Google retired the free Gemini CLI tier in June 2026, and Qwen Code was evaluated and rejected as a fallback; the sanctioned fallback is a manual manifest apply by the human.
* The git history was unified on 2026-12-19: the old automated backup history is preserved on the branch `main-backup-2026-12-19`, and `main` is the single line of development. The Obsidian Git plugin now auto commit-and-syncs every 10 minutes with pull-on-startup, complication free.
