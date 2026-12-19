# Organization

## PARA: the folder skeleton

| Folder | Holds | Layman version |
|---|---|---|
| Projects/ | Active project plans, human-authored only | Things with a finish line |
| Areas/ | Ongoing responsibilities | Things that never finish but recur |
| Resources/ | The knowledge itself: Hubs, Concepts, Technologies, Processed_Transcripts (lean sources), Bookshelf (full book notes), Arguments, Library | The reference library |
| Archives/ | Retired material and archived raw sources | Cold storage |
| Inbox/ | `Transcripts_to_Process/` raw captures; `Agent_Staging/` run folders for remote changes | The loading dock |

PARA (Projects, Areas, Resources, Archives) gives every file exactly one home based on its relationship to the owner: active, recurring, reference, or retired. Agents process Resources and Inbox; Projects and Areas are human territory.

## The STA taxonomy: three kinds of notes

The epistemic core is that knowledge has three distinct layers, and blurring them is how notes rot.

* **Source notes** are provenance anchors: one per non-book input (a video, an article, a course module). They stay lean: a thesis in one or two sentences, then three to eight receipts, verbatim quotes each tagged with a block ID. They live in `Resources/Processed_Transcripts/` and are the vault's evidence store.
* **Book notes** are the full-length counterpart for books: 18-section scholarly annotated notes (bibliographic header, reading snapshot, central argument, key themes, detailed notes, receipts, reflections) living in `Resources/Bookshelf/` with `category: book` and `origin: imported`. On_Tyranny is the gold-standard example.
* **Topic notes** are atomic: one concept per note (a technology, a technique, a term). Every factual claim inside cites its source with `[[Source_Note#^block-id]]`, so any claim can be traced to the exact quote it came from. Technologies are a subtype of topic with the same rules.
* **Argument notes** are the synthesis layer: positions, conclusions, and decisions built from topics. Only the human writes these, which keeps judgment where it belongs.

The effect is a citation chain: Argument → Topics → Sources/Books → the original material. Nothing in the vault is "I read this somewhere"; it is "this claim, from this receipt, in this source".

## Hubs and Bases: navigation that maintains itself

Classic note systems use "maps of content" (MOCs): manually curated index notes. They rot, because curation is manual. This vault replaces them with two mechanisms:

* **Hubs** are thin dashboards, one per knowledge domain, that mostly embed Bases queries. Grouping is driven by the `hub` property in each note's front matter, so a note joins a hub by being tagged, not by someone remembering to add a link.
* **Bases** are saved queries over front matter, effectively SQL views for notes. They live as real `.base` files in `Bases/` (pure YAML; the folder itself is the system namespace). Live dashboards include:

| Base | Purpose |
|---|---|
| Topic_Rollup | All topic notes with status and hub grouping |
| Reading_List | Sources queued or in progress |
| Arguments_Board | Argument notes by status, kanban-style |
| Cert_Objectives | Certification study progress |
| Vault_Timeline | Every note and event on a timeline (dots for dates, bars for ranges) |
| Library | Card-style view of library items with cover images |
| Bookshelf | Book notes arranged on shelves (bookshelf view) |

Because a dashboard is a saved query, it cannot drift from the data: it is always current because it is derived, not maintained.

## The plugin layer

Plugins are managed like code: grouped by the job they do, not by what they advertise. Six functional layers cover linking and semantics, search and navigation, dashboards and views, memory consolidation, writing and scholarship, and visualization labs. Every plugin sits in exactly one of three tiers, and the full inventory (54 enabled of 55 installed as of the last audit) lives in the vault's `Plugin_Stack.md`:

| Tier | Rule |
|---|---|
| Always-on | Core behavior; loads at startup |
| On-demand | Enabled for a session, disabled after |
| Benched | Installed but disabled until a deliberate decision |

Rules that keep the layer healthy:

* **Duplicate renderers are benched, not deleted.** Where several plugins do the same job (timelines, folder colors, galaxy views), one is active and the rest are benched.
* **The labs stay closed by default.** Visualization plugins drain startup speed and attention, so they open for sessions, not silently in the background. The phased rollout plan is `Neural_Activation.md`.
* **Exactly two sync mechanisms run at once.** The Box mirror and git (via the Obsidian Git plugin, auto commit-and-sync every 10 minutes, pull on startup). A third sync service stays disabled, because stacked sync layers create conflict copies and divergence.
* **Style enforcement is conservative.** The markdown linter runs minimal rules and never reformats front matter, so run manifests and the audit log stay byte-stable.
* **A root meta note is the source of truth.** When a plugin changes tier, its line in `Plugin_Stack.md` is updated, so the list cannot drift from reality.
* **Git state files are ignored.** `.smart-env/`, `graph.json`, and plugin data files are gitignored so commits track content, not chrome.

## Note anatomy: the born-linked rule

Every note is born linked, which is what keeps the graph useful instead of a pile of orphans:

* **Front matter** on every note: `type`, `status`, `hub` (for topics and hubs), `created`, and `tags`; source and book notes also carry `source id` / `url` / `isbn` / `cover`. This is the structured metadata the Bases query.
* **Two or more outbound links** to canonical nodes (topics, hubs, technologies, projects, sources) are required at creation.
* **A Core Node footer**: every note ends with a link back to a single root project note, tying the whole graph to one anchor.
* **A temporal layer**: `created` on everything; event notes add `event_date`, or `date_start`/`date_end` for ranges, which feeds the timeline Base.

Tags follow a fixed vocabulary (concept, technology, hub, source, project, area, dashboard, meta, audit, daily, plus domain-specific tags), so search and Bases filters behave predictably.

## Naming and style

Filenames use underscore/TitleCase (`SQL_Window_Functions.md`), acronyms uppercase (AI, LLM, SQL). This is permanent: a proposal to allow spaces in content-note filenames was denied on 2026-11-20 and must not be re-proposed. A style guide (`STYLE_GUIDE.md`) defines the callout vocabulary and cover-image rules, and a CSS snippet layer keeps visual styling consistent. Content conventions matter more than looks, though: lean sources, atomic topics, cited claims.
