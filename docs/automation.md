# Automation

## The two agents

Both agents are Markdown prompt files in `Agents/`, executed by a free CLI runtime. The current runtime is the **Antigravity CLI (`agy`)**, which picks up its conventions from `AGENTS.md` in the vault root (legacy `GEMINI.md` / `QWEN.md` copies are kept for other runtimes). No paid service is involved anywhere in the loop. If the runtime is unavailable (e.g. quota exhausted), the sanctioned fallback is a manual manifest apply by the human, attributed in the audit log.

### Source Processing Agent

Turns raw input into linked knowledge, one source at a time:

1. Read the material from `Inbox/Transcripts_to_Process/`.
2. Books go to `Resources/Bookshelf/` as full 18-section scholarly notes; everything else becomes a lean source note in `Resources/Processed_Transcripts/`: a thesis plus three to eight receipts, each quote tagged with a block ID.
3. Create or update atomic topic notes, every claim citing `[[Source_Note#^block-id]]`; prefer updating an existing topic over creating a duplicate (search first).
4. Attach front matter, at least two outbound links, and the Core Node footer in the same pass. No placeholder shells.
5. Log the run in `Vault_Audit_Log.md` (`Logged: yes`).

### Vault Audit Agent

Runs weekly as a health check and flags instead of fixing, the same discipline as a monitoring script that reports rather than auto-remediates:

| Check | What it catches |
|---|---|
| Orphans | Notes with fewer than two outbound links |
| Missing footers | Notes without the Core Node footer |
| Uncited claims | Topic bullets without a `[[...#^block-id]]` citation, flagged `[?]` plus a TODO |
| Hub property sync | Topic `hub` values that do not match an existing hub note |
| Temporal layer | Missing `created`, or event notes without date fields |
| Staging drift | `RUN-*` folders older than seven days sitting unapplied |
| Naming drift | Filenames violating the Underscore/TitleCase rule (a spaces-for-content-notes proposal was permanently denied on 2026-11-20; do not re-propose it) |

Findings land in a review dashboard rather than a wall of text: the audit lenses are embedded in one page, so the pass reduces to linking the orphans, tagging the untagged, and clearing stale staging.

## Guardrails

* **Human territory is fenced.** Agents never edit `Projects/` or `Resources/Arguments/`. Planning and synthesis stay human. Agents process and audit; the human decides.
* **The log is mandatory.** Every run that creates, edits, archives, links, or deletes anything appends to the audit log, ending `Logged: yes`. No-change runs log too. If an agent cannot write to the log, it must say so in its report instead of failing silently.
* **Remote changes are staged, never direct.** The in-chat AI drafts into `Inbox/Agent_Staging/RUN-*/`; a human grants or denies by deletion; the local agent (or the human, as fallback) applies per the manifest (see Architecture).
* **Exactly two sync mechanisms run at once.** The Box mirror and git. Any third sync service stays disabled, because stacked sync layers create conflict copies and divergence (remotely-save was uninstalled for exactly this reason).
* **Box reads are not ground truth.** The Box connector can mis-decode emoji on read; always verify bytes by file size and SHA-1, and never re-upload content read from Box.
* **The NOMAD boundary holds.** NOMAD content never enters the vault; local AI is read-only over vault notes at most; all vault writes go through the bridge.

## The audit log

The audit log is append-only. Each run gets a heading and one line per change:

```
- ACTION path — reason
```

plus a SUMMARY line per run, and the section always ends with `Logged: yes`. It is never rewritten, reordered, or trimmed. Combined with git's automatic commits, that yields two recoverable histories: intent (log) and state (git).

## Cost and failure modes

Runtime cost is $0: free CLI runtime, free editor, free private repo, free Box sync. The failure modes are deliberate:

* **Runtime goes away?** The vault is plain Markdown; any other CLI agent that reads a conventions file can take over, or the human applies manifests manually. The prompts are portable files.
* **Agent misbehaves?** It is only trusted to touch Resources and the Inbox; everything else requires a human.
* **Bad change lands?** Git rolls it back byte-for-byte, and the log explains what and why.
* **Git histories diverge?** Resolved once by preserving the stale remote line as a backup branch and force-pushing the unified history; since then, plain pull/push is complication free.
