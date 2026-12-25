
# Architecture

## The stack

| Layer | Tool | Role |
|---|---|---|
| Editor | Obsidian | Editing, wikilinks, graph view, plugin host |
| Data | Plain Markdown files | The vault itself, one file per note |
| Sync and off-site copy | Box Drive, folder `Griot` | Local editing with continuous sync |
| Version history | git + private GitHub remote `JLeon101/Griot` | Byte-level source of truth, pushed automatically by the Obsidian Git plugin every 10 minutes |
| Agent runtime | Antigravity CLI (`agy`), free | Runs the two agents locally, reads `AGENTS.md` in the vault root |
| Drafting | In-chat AI (Vibe) with a Box connector | Drafts new files remotely into the staging area; can never update or delete |
| Offline reference layer | (removed 2026-12-25: Project NOMAD dropped) | Previously a self-hosted offline server outside the vault; no longer part of the system |

Nothing in the stack is paid: the editor's personal tier, the private repo, Box, the agent runtime, and the plugins are all free.

## The data flow

Raw input becomes linked knowledge through one pipeline:

```mermaid
flowchart TD
    A["Raw input"] --> B["Inbox/Transcripts_to_Process"]
    B --> C["Source Processing Agent"]
    C --> D["Lean source note in Resources/Processed_Transcripts"]
    C --> B2["Full scholarly book note in Resources/Bookshelf"]
    D --> E["Topic notes in Resources/Concepts and Technologies"]
    E --> F["Hubs and Bases"]
    E --> G["Argument notes, human only"]
    H["Vault Audit Agent, weekly"] --> B
    H --> E
    E --> I["git commit and push via Obsidian Git plugin, every 10 min"]
    E --> J["Box sync"]
```

For the full picture, an engineering-style schematic of the entire system (zones, numbered flows, line-style key, and a schedule of when each flow fires) is included alongside this document: [system-schematic.svg](system-schematic.svg) (Rev 2.0, current as of 2026-12-19; note: schematic still shows the NOMAD boundary, removed 2026-12-25).

In words: material lands in `Inbox/Transcripts_to_Process/`. The Source Processing Agent converts non-book input into a lean source note (a thesis plus a handful of verbatim receipts, each with a block ID) in `Resources/Processed_Transcripts/`, and full books into 18-section scholarly notes in `Resources/Bookshelf/` (`category: book`, `origin: imported`). Topic notes in `Resources/Concepts/` and `Resources/Technologies/` cite `[[Source_Note#^block-id]]` on every claim. Hubs and Bases dashboards assemble themselves from note metadata. The human writes argument notes, which synthesize topics into positions and are off-limits to agents. The Vault Audit Agent runs weekly and checks structure, never content.

## Two layers of truth

* **The audit log is the narrative layer.** `Vault_Audit_Log.md` at the vault root is newest-first: new run sections are prepended after the header (existing entries are never rewritten), each with a run heading, one line per change (action, path, reason), and a summary per run. Every applied run ends its section with `Logged: yes`. Even no-change runs are logged. It answers "what was done and why".
* **git is the proof layer.** The free Obsidian Git plugin auto commit-and-syncs roughly every ten minutes and pulls on startup. It answers "exactly which bytes changed, and can we roll back". Editor and plugin state files (`.obsidian/workspace*`, `.obsidian/graph.json`, `.smart-env/`, semantic-linker and brain-growth data) are gitignored, so commits track content, not chrome.

On any disagreement between the two, git wins. This split mirrors how a ticketing system relates to configuration backup: the ticket explains intent, the backup proves state. (The remote history was unified on 2026-12-19 after a diverged automated-backup line; the old line is kept as the branch `main-backup-2026-12-19`.)

## Remote changes: the two-phase Box bridge

The in-chat AI can create and read files in the vault's Box folder, but never update or delete them. That constraint became a feature: every remote change follows a two-phase protocol (`Agents/Vibe_Bridge_Protocol.md`).

1. **Draft.** The in-chat AI, acting under the source-processing conventions, uploads new files into a run folder `Inbox/Agent_Staging/RUN-<date>-<NN>/` together with a `_RUN_MANIFEST.md`: final paths, exact edits to existing files (Box cannot update, so edits are manifest instructions), the verbatim audit-log section to append, and a compliance checklist.
2. **Grant or deny.** The human reviews the staged files and deletes anything rejected. Deletion is the only veto needed. Superseded runs are deleted before their replacement is applied, with a do-not-double-apply rule in the manifest.
3. **Apply.** A standing command in the local agent runtime (Antigravity CLI) moves the surviving files to their final paths, applies manifest edits verbatim, appends the audit-log section ending `Logged: yes`, clears the run folder, and reports. If the runtime is unavailable, the sanctioned fallback is a manual apply by the human, attributed in the log.

Integrity rules:

* Staged files are verified before applying (size and SHA-1 against the manifest, link count, footer, front matter, citations). Box *reads* can show emoji mojibake even when the stored bytes are clean, so verification uses file size/SHA-1, never re-uploaded Box-read content.
* On any conflict the agent stops and reports instead of improvising.
* A run folder older than seven days is treated as structural drift by the audit agent, the same way an overdue change ticket would be.

That is change management applied to a folder of notes: draft, approval, deployment window, audit trail.

## The NOMAD boundary

Project NOMAD (Ollama + dashboard + Kiwix RAG, Apache 2.0) runs on the same machine at `C:\Users\jleon\Nomad`, deliberately outside the vault, with the AI module enabled (Qwen 3 8B on an RTX 2070 SUPER). Its hard rules, recorded in `AGENTS.md` and `Resources/Technologies/Project_Nomad.md`: NOMAD content never enters the vault, any local AI is read-only over vault notes at most, and all vault writes still go through the bridge staging. The full Wikipedia (~125 GB) stays in NOMAD; only selectively imported articles may enter the vault via a run. The pattern is general: an external layer is documented inside the vault, never contained by it.
