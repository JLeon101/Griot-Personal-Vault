# Reference

## Folder map

| Path | Contents |
|---|---|
| `Inbox/Transcripts_to_Process/` | Raw sources awaiting processing |
| `Inbox/Agent_Staging/` | Two-phase staging: `RUN-<date>-<NN>/` folders + `_RUN_MANIFEST.md` |
| `Resources/Processed_Transcripts/` | Lean source notes (provenance anchors) for non-book input |
| `Resources/Bookshelf/` | Full 18-section scholarly book notes (`category: book`, `origin: imported`) |
| `Resources/Concepts/` | Topic notes (atomic, cited) |
| `Resources/Technologies/` | Technology dossiers (topic subtype); also Project_Nomad.md |
| `Resources/Arguments/` | Human-only synthesis |
| `Resources/Hubs/` | Hub dashboards (embedded Bases) |
| `Resources/Library/` | Library items (card view, cover images) |
| `Projects/`, `Areas/` | Human-authored plans and responsibilities |
| `Agents/` | Agent prompts and the bridge protocol (`Vibe_Bridge_Protocol.md`) |
| `Bases/` | Saved-query dashboards as real `.base` files |
| `Archives/` | Retired material and archived raw sources |
| `AGENTS.md` | Agent conventions (read by Antigravity CLI; legacy GEMINI.md / QWEN.md copies) |
| `SETUP_LOCAL.md` | Local machine setup, paths, and routes |
| `Vault_Audit_Log.md` | Append-only change log; every applied run ends `Logged: yes` |
| `STYLE_GUIDE.md` | Visual and content conventions |
| `Home.md` | Dashboard embedding the main Bases |
| `Plugin_Stack.md` | Plugin inventory grouped by job, with tier assignments |
| `Neural_Activation.md` | Phased activation plan for the plugin layer |

## Note types

| `type` | What it is | Who may create it |
|---|---|---|
| `source` | Lean provenance anchor: thesis plus receipts with block IDs (in Processed_Transcripts) | Agent or human |
| book note | Full 18-section scholarly annotated note (in Bookshelf, `category: book`) | Agent or human |
| `concept` (topic) | Atomic concept note, every claim cited | Agent or human |
| `technology` | Topic subtype for tools and certifications | Agent or human |
| `hub` | Thin cluster dashboard embedding Bases | Human (agent verifies consistency) |
| `argument` | Synthesis: positions and conclusions | Human only |
| `project`, `area` | Plans and responsibilities | Human only |

## Front-matter schema

| Key | Applies to | Purpose |
|---|---|---|
| `type` | all notes | Note kind; drives Bases filters and agent rules |
| `status` | most notes | Lifecycle (to-read, queued, in-progress, done) |
| `hub` | topics and hubs | Hub membership; the grouping Bases query |
| `source id` / `url` | sources | Provenance back to the original material |
| `isbn` / `cover` / `author` / `rating` | book notes | Bookshelf display and cover lookup (Open Library) |
| `category` / `origin` | library and book notes | Bases filters (`category == "book"`, `origin: imported`) |
| `created` | all notes | Temporal layer; feeds Vault_Timeline |
| `event_date` (or `date_start`/`date_end`) | event notes | Timeline dots and bars |
| `tags` | all notes | Fixed vocabulary plus domain tags |

## Link and citation grammar

| Construct | Example | Meaning |
|---|---|---|
| Wikilink | `[[SQL_Window_Functions]]` | Unidirectional note link; backlinks are built automatically |
| Cited receipt | `[[Source_Note#^r3]]` | Points at a specific verbatim quote (block ID) in a source note |
| Receipt embed | `🧾 {{[[Note#^rN]]}}` | Embeds the receipt inline (shortest-path note name) |
| Core Node footer | `> Core Node: [[Projects/<root>]]` | Root anchor on every note |
| Uncited flag | `[?]` | Audit agent mark for a claim awaiting a citation |

## Bases inventory

Nine real `.base` files in `Bases/`: Topic_Rollup, Reading_List, Arguments_Board, Cert_Objectives, Vault_Timeline, Library, Bookshelf, and related views, all querying front matter.

## Vault stats

| Metric | Value |
|---|---|
| File and note counts | Tracked per run in `Vault_Audit_Log.md` (append-only, so the history is the stats) |
| Live Bases dashboards | 7 user-facing dashboards (9 `.base` files total) |
| Agent runs logged | Every session, including no-change runs, ending `Logged: yes` |
| Monthly operating cost | $0 |
