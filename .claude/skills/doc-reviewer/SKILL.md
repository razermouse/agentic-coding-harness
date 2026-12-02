---
name: doc-reviewer
description: 'Reviews a project documentation file (docs/, CLAUDE.md, .claude/rules/, README) for accuracy, clarity, conciseness, completeness, consistency and logic, including a reverse sweep for claims this change made false elsewhere. Report-only when run by a reviewer agent.'
---
# Documentation Reviewer

Review a project documentation file (`docs/*.md`, `CLAUDE.md`, `AGENTS.md`, `.claude/rules/*.md`, top-level `README.md`) against the rest of the project's docs, the source code (when it exists), and the project's stated conventions. Identify and fix issues across six axes — then write the corrected file back to disk.

## Mode

- **Report-only** (default, and always when run by a `reviewer-*` agent via `/review-docs`): produce the findings table in § Output Format with each "Fix Applied" cell describing the *proposed* fix. Write nothing.
- **Apply** (only when the owner has approved the findings): make the listed fixes to the file, and nothing else.

Where this skill says "fix" below, read "propose a fix" in report-only mode.

This skill is the prose-doc analog of `review-task-file`. It does **not** review task files (that skill owns the task-file format in `tasks/_TEMPLATE.md`), and it does **not** review source code (use `code-review` for that).

## When to Use This Skill

- After drafting a new doc in `docs/`, before committing.
- When updating an existing doc whose surrounding docs have moved on (cross-reference drift).
- During a pre-PR sweep when multiple docs were touched in the same change.
- When porting a doc pattern from another project — to verify the doc fits *this* project's conventions, not the source project's.

Do NOT use this skill for:

- Task files (`tasks/**/*.md`) — use `review-task-file`.
- Source code review — use `code-review`.
- Security-focused review of docs that describe a security posture — use `security-reviewer` for that lens, then this skill for prose review.
- Generating new docs from scratch — there is no doc-writer skill; this one only fixes existing files.

## Before You Begin

Read the following before reviewing any doc file:

- The project's repo-root `CLAUDE.md` — the governing doc for the project. Establishes which other docs exist and what each owns, including the iron rules and spec-driven law.
- All `.claude/rules/*.md` files — imperative rules that may bind the doc you're reviewing.
- All sibling docs in the same directory as the doc under review (`docs/*.md` for a `docs/` review).
- The doc being reviewed, **in full**, before forming any opinion.
- For docs that reference source files: read those source files and verify the references.
- For docs that reference examples or fixtures: check the path exists and contains what the doc says it does.

> **Note:** This project has no `AGENTS.md` — `CLAUDE.md` is the single root governance doc. `.claude/rules/*.md` files are the imperative rule set.

## Reference Documentation (project-discovered)

This skill is project-agnostic; it discovers the relevant docs from the project rather than hardcoding paths. The following are the typical anchors to look for:

| Doc family | What to read | Why |
|---|---|---|
| Repo-root governance | `CLAUDE.md` | Source of truth for which docs exist, what's authoritative, what's deferred |
| Imperative rules | `.claude/rules/*.md` | Hard rules the doc may inherit or contradict |
| Spec / design | `docs/PRD.md`, `docs/DESIGN.md`, `docs/ARCHITECTURE.md` (whichever exist) | The "what" and "how" of the system |
| Vocabulary | `docs/GLOSSARY.md` | Canonical terms; flag drift if the doc invents new terms for existing concepts |
| Conventions | `docs/CODING_STANDARDS.md`, `docs/TESTING.md` | The "how do we build/test/style" rules |
| Operational | `docs/RUNBOOK.md` | Commands and procedures the doc may reference |
| Security | `docs/SECURITY.md`, `docs/_triage_*.md` | What's in/out of scope security-wise |

If a doc the under-review file references does not exist, that's a finding (broken link), not a precondition failure — flag it.

## Project Context (project-discovered)

The skill must adapt to whatever stack the project uses. Look at the project root for:

- `package.json` / `pyproject.toml` / `Cargo.toml` / `go.mod` — language and framework cues.
- `Dockerfile` / `docker-compose.yml` — deployment cues.
- `.claude/rules/` — explicit project conventions.
- `CLAUDE.md` — companion-doc index naming the canonical docs.

Do **not** assume the project follows any one stack. If you find yourself about to flag "this should use Vitest" or "this should use Prisma", verify against the project's actual stack first. The doc you are reviewing may legitimately use a different stack from another project's defaults.

## Steps

1. **Read the doc in full.** Do not form opinions yet. Note the doc's stated audience and status (look for the `> **Status:**` blockquote and `> **Audience:**` line if present).

2. **Read the doc's stated companions.** Most docs declare their companions in a header line like *"Companion to: PRD.md, DESIGN.md, ..."*. Read each. The doc's claims must reconcile with theirs.

3. **Read the repo-root governance docs.** Specifically `CLAUDE.md` and `AGENTS.md`. The doc under review must not contradict them.

4. **Read the rules.** Every file in `.claude/rules/`. A doc that violates an imperative rule is the highest-severity finding.

5. **Read referenced source files / fixtures.** For every relative-path link in the doc (`[`src/foo.py`](../src/foo.py)`), verify the file exists or — if the doc is pre-implementation — verify the path follows the project's documented directory conventions. Forward references to unimplemented files are acceptable when the doc explicitly flags them as such (e.g., "added during Phase 1"); flag them only when they are silent forward references.

6. **Check the header block.** Verify:
   - `> **Status:**` line present and reasonable (Draft v0.1, Stable, Deprecated).
   - `> **Audience:**` line present, if applicable.
   - `> **Companion to:**` lists docs that exist in this repo (no broken refs).
   - The H1 title matches the filename.
   - There is exactly one H1 in the file.

7. **REVERSE SWEEP — do this before the six axes, and do it mechanically.**

   The six axes below all look *inward*: is this doc, on its own terms, accurate and coherent?
   That misses the most damaging failure in this project, which is **outward**: a change lands
   here that makes a claim in a *different* doc false, and nobody looks there.

   This happens repeatedly and expensively. Typical shapes: a change amends two docs but not
   the third doc that *owned* the requirement being removed, silently dropping a control; a fix
   to one section contradicts a sentence four lines away; a tool or pipeline is removed and
   "X runs this" claims survive in every file that wasn't top-of-mind at the time.

   Every one of those was eventually caught by a reviewer improvising this sweep. None was
   caught by the skill requiring it. So:

   For each behaviour, user-facing string, symbol, threshold, or file path this change
   **invalidates**, `grep -rn` it across all of `docs/`, `.claude/rules/`, `.claude/skills/`
   and `CLAUDE.md` — then **account for every hit**: amend it, mark it superseded in place, or
   state why it is still true. Do not stop at the docs the change already touches; the whole
   point is that the owning doc is usually one you were not editing.

   **Grep broadly and filter by reading — not by regex.** The sweep that found those 13 stale
   claims was itself filtered with a keyword alternation (`run|pass|fail|green|…`) and missed a
   14th hit in `test-writer/SKILL.md`, because that line happened to phrase the same stale claim
   without any of the keywords. A narrowing filter reintroduces exactly the judgement-based
   blind spot this step exists to remove. Grep the bare term, read every hit.

   Report unaccounted hits as findings. A stale sibling assertion is at least a Medium — it is
   how a doc set silently starts disagreeing with itself, and the security-control loss above
   is what it costs at the top of the range.

8. **Review for the six axes (in order):**

   - **Accuracy.** Every factual claim in the doc must be true given the rest of the project. File paths exist or follow conventions. Code blocks parse. Tool versions match `package.json` / `pyproject.toml`. Quoted text from cited sources matches. Cross-references to other docs land on real sections.
   - **Clarity.** Ambiguous sentences. Unexplained jargon (the first use of a term should either be self-explanatory or link to GLOSSARY). Contradictions within the doc. Sentences that try to say two things at once.
   - **Conciseness.** Repeated information that adds no signal. Filler phrases. Multi-paragraph explanations of one-paragraph ideas. Three sentences saying what one would.
   - **Completeness.** Missing sections (the doc claims to cover X but doesn't). Missing cross-references (doc names a related concept without linking). Missing examples for non-obvious patterns. Acceptance / success criteria that don't fully cover the requirements they describe.
   - **Consistency.** Terminology drift (using "asset" and "component" interchangeably without explanation). Formatting inconsistencies (some tables aligned, some not). Inconsistent code-block language tags. Header-level skips (H2 → H4). Cross-references that use different forms (`[link](path.md)` vs `path.md` bare).
   - **Logic.** Conclusions that don't follow from premises. Circular references. Recommendations that contradict project rules. Ordering that puts dependent concepts before the concepts they depend on.

9. **Cross-check terminology against `docs/GLOSSARY.md` if it exists.** Flag any term used in the doc that has a different definition (or no entry) in the glossary. If the doc invents a new term that should be added to the glossary, flag it as a Completeness finding for the glossary, not the doc under review.

10. **Identify all issues and categorize each finding** by the six axes above. Do not pad findings; if a doc is solid, say so.

11. **Fix all issues directly in the file.** Rewrite the file with all corrections applied. Surgical edits over rewrites — preserve the author's voice and structure. Do not produce a separate "review report" file — the output is the corrected doc on disk plus a summary in your `attempt_completion` message.

## Anti-Patterns to Avoid

- ❌ **Do not** review the doc without first reading its companion docs. Cross-reference correctness is half the value of this skill.
- ❌ **Do not** flag style preferences as issues. Only flag deviations from documented project conventions.
- ❌ **Do not** apply conventions from another project. If the under-review doc legitimately uses pytest, do not "fix" it to use Vitest because some other project does.
- ❌ **Do not** rewrite the entire doc from scratch. Targeted corrections only.
- ❌ **Do not** remove forward references to unimplemented files when the doc explicitly flags them as such ("added during Phase 1", "doesn't exist yet"). Those are deliberate.
- ❌ **Do not** add speculative content ("you might also want to mention…"). Only add what is clearly missing given the stated audience and scope.
- ❌ **Do not** silently change the doc's stated audience or status. If the audience is wrong, flag and ask.
- ❌ **Do not** change the doc's overall structure (section ordering, H2 headings) unless the existing structure is genuinely illogical. Author intent is in the structure.
- ❌ **Do not** invent code or commands. If you would add a code block, you must first verify it works against the project's actual stack.

## Guidelines

- **Preserve the author's voice and structure.** Fix the expression, not the idea. If the idea itself is wrong, flag it for the user — don't substitute your own.
- **Use clickable Markdown links** in your findings table (`[`docs/FOO.md`](../../docs/FOO.md) §3.1`).
- **Forward references** to files that don't exist yet are fine when the doc names them as such. Flag silent forward references; preserve flagged ones.
- **Status drift** — if the doc says `Status: Stable` but contradicts current source, flag both: the inaccuracy and the stale status.
- **Cross-doc drift** — when two docs disagree on the same fact, fix the under-review doc to match the more authoritative companion (usually CLAUDE.md > spec docs > convention docs > runbook). When neither is clearly authoritative, surface the conflict to the user instead of picking one.
- **Glossary alignment** — if `docs/GLOSSARY.md` exists, the under-review doc must use the same terms for the same concepts. Flag drift; do not silently rename.
- **Companion-doc consistency** — when the under-review doc claims "see DESIGN.md §3 for X", verify §3 actually covers X. Section-number references are a common drift surface.

## Output Format

The output is the **corrected doc written back to disk** at its original path.

After writing the file, use `attempt_completion` to report:

```
## Doc Review Complete

**File:** `path/to/doc.md`

### Findings & Fixes

| # | Axis | Location | Finding | Fix Applied |
|---|------|----------|---------|-------------|
| 1 | Accuracy | §3.2 | `lib/foo.py` referenced; project uses `src/lib/foo.py` | Updated path |
| 2 | Completeness | §4 Caveats | Lists three caveats but the spec doc names five | Added the two missing caveats |
| 3 | Consistency | §5, §7 | "asset" used interchangeably with "component" | Standardized on "asset" per GLOSSARY |
| 4 | Clarity | §1.2 | Sentence "...the deterministic core, when not in deterministic mode..." is contradictory | Reworded |
| 5 | Conciseness | §6 | Three paragraphs restating §2 content | Cut to one cross-reference |
| 6 | Logic | §3 ordering | "Validation" section precedes "Parsing" but parsing produces validation input | Swapped order |

### Cross-Doc Conflicts Surfaced (Not Auto-Fixed)

_(Conflicts that need user judgment to resolve — list each with the conflicting docs and a recommendation.)_

| # | Docs in conflict | Conflict | Recommendation |
|---|------------------|----------|----------------|
| 1 | `docs/A.md §2` vs `docs/B.md §5` | A says X, B says Y | Recommend X because [reason] |

### Sections Reviewed and Confirmed Correct

_(Sections audited and found to be accurate, consistent, and complete. Listed to confirm coverage.)_

- §1 Status header
- §2 Data classification table
- ...

### No Findings

_(If the doc is solid as-is, say so explicitly. Do not manufacture findings.)_
```

If multiple docs are being reviewed in sequence (e.g., a sweep of `docs/`), produce one report block per doc and end with a **Cross-doc summary** noting any drift identified across the set.
