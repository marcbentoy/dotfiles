---
name: marc-done-ticket
description: Use for /mdt or when finishing work tied to a ticket, after merging a PR or preparing a ticket branch for handoff, or when asked to wrap up or close out a ticket, update integrated docs, knowledge bundles, and progress journals, or clean up git worktrees and branches.
---

# Marc Done — Ticket (`/mdt`)

## Overview

A ticket is not wrapped up until its integrated documentation reflects what shipped, progress is recorded in the right personal/work vault, the ticket state matches reality, and git state is safely cleaned up.

**Core principle:** Inspect first, draft local doc/knowledge/progress updates matched to the active workspace before proposing cleanup, and **never mutate external state (tickets, remote branches), write to personal/work vaults, or run destructive git cleanup without explicit user confirmation.**

**Alias:** `/mdt`

## Workspace Context (Personal vs Work)

Determine the active workspace profile from the canonical path (`pwd -P`; if inside a linked git worktree outside `~/projects` and `~/bfx`, fall back to the main repo path from `git rev-parse --path-format=absolute --git-common-dir`):

| Workspace Path | Profile | Progress Journal Target | Knowledge Bundle(s) | Typical Tracker |
|----------------|---------|-------------------------|---------------------|-----------------|
| `~/projects/**` | **Personal** | `~/secondbrain/dailynotes/YYYY-MM-DD.md` under `# Logs` | Repo-local (`okf-base.yaml` / `knowledge/index.md`) | Linear / GitHub Issues |
| `~/bfx/**` | **Work (Benefex)** | `~/bfx/docs/okf-me/journal/daily/YYYY-MM-DD.md` under `## Log` (plus optional `projects/<slug>.md` / `achievements/`) | Repo-local and/or shared factual bundle `~/bfx/docs/okf/` | Jira (`benefex.atlassian.net/browse/<KEY>`) / GitHub Issues |
| Anywhere else | **Other** | `N/A` (ask only if user wants to log to a specific vault) | Repo-local only | Auto-detect |

Never cross-log personal tickets into `~/bfx/docs/okf-me` or Benefex tickets into `~/secondbrain`.

## The Four Phases (Strict Order)

Execute in order. Do not update tickets, write to vaults, or delete branches/worktrees before auditing docs.

### Phase 1: Inspect State (Read-Only)

Gather facts across all five surfaces before changing anything:

1. **Git & PR lifecycle** — determine:
   - Whether `cwd` is inside a linked worktree (`git worktree list`, `git rev-parse --git-common-dir`)
   - Working tree cleanliness (`git status --short` — note modified AND untracked files)
   - Current branch, base branch, unpushed commits, and PR state (`gh pr view` or `git log`)
   - Whether the branch was **merged**, **squash-merged** (compare `git rev-parse HEAD` against the merged PR's `headRefOid`), **open in PR**, or **unpushed**
   - Diff of what shipped (`git diff <base>...HEAD --stat` or the merge commit)
2. **Code documentation** — check which repo docs are affected by the diff:
   - Agent/project guides (`CLAUDE.md`, `AGENTS.md`, `README.md`)
   - Module/API/architecture/deployment docs (`docs/**`, specs, plans, roadmaps)
3. **Knowledge bundle** — detect repo-local `okf-base.yaml` or `knowledge/index.md`, and for `~/bfx/**` workspaces also check `~/bfx/docs/okf/` for matching domain/service pages (if absent, mark `N/A` — never scaffold one unasked).
4. **Issue tracker** — detect the active tracker from available tools and branch/PR references:
   - Linear MCP (`get_issue`, `list_issue_statuses`)
   - Jira MCP/CLI
   - GitHub Issues (`gh issue view`)
   - If none configured or no ticket ID found, mark `N/A` (or switch to `marc-done-session` if no ticket is involved).
5. **Progress journal (workspace-routed)** — check the resolved target for today's local date:
   - **`~/projects/**` (Personal):** check whether `~/secondbrain/dailynotes/YYYY-MM-DD.md` exists and has a `# Logs` section (if `~/secondbrain` is absent, mark `N/A`).
   - **`~/bfx/**` (Work):** check whether `~/bfx/docs/okf-me/journal/daily/YYYY-MM-DD.md` exists and has a `## Log` section, and whether a matching `~/bfx/docs/okf-me/projects/<repo-slug>.md` exists (if `~/bfx/docs/okf-me` is absent, mark `N/A`). Read only the relevant daily/project file — treat `okf-me` as private per its `CLAUDE.md`.

### Phase 2: Draft Local Doc, Knowledge & Progress Updates

Never skip or silently punt doc/knowledge/progress updates because the user is tired or the PR is already merged.

- **Code documentation:** Draft concrete edits to every doc invalidated or left incomplete by the shipped diff (new endpoints, schemas, env vars, roadmap status, architecture rules).
- **Knowledge bundle (when detected):** Follow `okf-open-knowledge-format` rules:
  - Read `okf-base.yaml` (or bundle `meta/conventions.md` in `~/bfx/docs/okf/`) first; update affected concept files while preserving all required YAML frontmatter (e.g. `type`, `title`, `description`, `status`).
  - Sync `index.md` if concepts were added, renamed, or changed in scope (no frontmatter in `index.md`, except optional `okf_version` in root `index.md`).
  - **Prepend** a newest-first entry to `log.md` (no frontmatter in `log.md`).
  - Under `~/bfx/**`, keep the split strict: **shared codebase/feature facts** go in repo docs or `~/bfx/docs/okf/`, while **your progress/status** goes in `~/bfx/docs/okf-me/`.
- **Where edits go (keyed to git lifecycle):**
  - **Unmerged / Open PR:** Apply or stage edits locally on the feature branch, and **ask before pushing** if CI is running or reviews are approved.
  - **Already merged:** Never commit directly to `main`. Draft concrete edits to apply on a small follow-up branch (`docs/<ticket>-wrap-up`) or present the exact proposed diff for approval before creating a follow-up PR.
- **Progress journal entry (do NOT write until confirmed at the gate):**
  - **Personal (`~/projects/**` → `~/secondbrain/dailynotes/YYYY-MM-DD.md`):**
    - **Placement:** Prepend newest-first directly under `# Logs` (separated by a blank line from the entry below).
    - **Format:** Local 24-hour time in brackets, a short title bullet, and 1–3 tab-indented sub-bullets:
      ```markdown
      [HH:MM]
      - Short plain title
      	- One short sentence in simple, everyday words.
      	- Optional second short sentence (no jargon or file paths).
      ```
    - **Tone:** Ultra-short, plain, non-technical personal journal. Use `[[Project Name]]` and `[[TICKET-ID]]` wikilinks naturally.
  - **Work / Benefex (`~/bfx/**` → `~/bfx/docs/okf-me/`):**
    - **Daily journal (`journal/daily/YYYY-MM-DD.md`):** Prepend newest-first directly under `## Log` (replace an empty `- ` placeholder if present; separate by a blank line from any entry below) using the same `[HH:MM]` format:
      ```markdown
      [HH:MM]
      - [[TICKET-KEY]] short progress title
      	- Concise factual summary of what shipped or moved to review (repo/PR #, follow-ups if any).
      ```
      If today's daily note does not exist yet, follow `~/bfx/docs/okf-me/templates/Daily Note Template.md` (`type: Journal Entry`, `title: YYYY-MM-DD dddd`, `tags: [daily]`) and **do not** add `generated:` (daily notes are human-authored).
    - **Optional project / achievement note:** When a ticket merges or advances a tracked project, optionally offer to update `projects/<slug>.md` (if one exists) or draft `achievements/YYYY-MM-<slug>.md` for notable shipped outcomes — following `~/bfx/docs/okf-me/meta/conventions.md` and `meta/templates.md` (`generated: { by: <agent>/<model>, at: <ISO8601> }`, evidence links to Jira URL / PR / `../../okf/...`, and updating `index.md` + `log.md`).
    - **Vault guardrails (`okf-me/CLAUDE.md` & `meta/privacy-and-access.md`):** Never rewrite or reformat existing human-authored text; never invent achievements, feedback, or sentiment; never store secrets, tokens, customer data, or NDA details; never copy `okf-me` content into `~/bfx/docs/okf/`, commits, PRs, Jira comments, Confluence, or any external service; `okf-me` is local-only with no remote (never push).
- If a surface truly needs no changes after checking the diff, record it explicitly as `Up to date` (not skipped).

### Phase 3: Confirmation Gate (Mandatory)

**STOP before ANY external mutation, vault write, or destructive git command.** Present one concise wrap-up summary covering every surface:

| Surface | Status / Proposed Action |
|---------|--------------------------|
| **Code docs** | Files updated locally / follow-up branch / `Up to date` |
| **Knowledge bundle** | Concepts + `index.md` + `log.md` updated (repo-local or `~/bfx/docs/okf/`) / `Up to date` / `N/A` |
| **Ticket** | `<Tracker> <ID>`: proposed status (`Done` vs `In Review`) + exact comment summary |
| **Progress journal** | Target vault (`~/secondbrain/dailynotes/YYYY-MM-DD.md` `# Logs` or `~/bfx/docs/okf-me/journal/daily/YYYY-MM-DD.md` `## Log` + any `projects/` or `achievements/` update, or `N/A`) + exact drafted `[HH:MM]` entry |
| **Git cleanup** | Target `main` sync, worktree removal, local/remote branch deletion, and any untracked files found |

Ask the user to approve (or adjust) the external, vault, and cleanup actions in a single prompt.

### Phase 4: Execute Approved External & Cleanup Actions

Only after explicit user approval:

1. **Doc/knowledge follow-up** (if approved): Commit/push on the active branch or create the small `docs/<ticket>-wrap-up` follow-up branch & PR (and apply any approved `~/bfx/docs/okf/` factual updates).
2. **Ticket update:**
   - **Merged PR:** Transition to completed state (e.g. `Done` / close GitHub issue) and post a concise wrap-up comment (PR link, what shipped, docs updated).
   - **Open PR / Pre-merge:** Transition to review state (e.g. `In Review`), never `Done`; post handoff comment with PR link and CI/review status.
3. **Progress journal** (if approved):
   - **`~/projects/**`:** Prepend the approved `[HH:MM]` entry directly under `# Logs` in `~/secondbrain/dailynotes/YYYY-MM-DD.md` (only create today's note if approved).
   - **`~/bfx/**`:** Prepend the approved `[HH:MM]` entry directly under `## Log` in `~/bfx/docs/okf-me/journal/daily/YYYY-MM-DD.md` (only create today's note from `templates/Daily Note Template.md` without `generated:` if approved). Apply any approved `projects/<slug>.md` / `achievements/` draft + `index.md` / `log.md` sync. Never push `okf-me`.
4. **Git & worktree cleanup (keyed to lifecycle state):**

| Lifecycle State | Safe Cleanup Action |
|-----------------|---------------------|
| **Merged (regular)** | From main repo (`git -C <main-repo>`): `fetch --prune`, fast-forward `main`, `worktree remove`, `worktree prune`, `branch -d <branch>` |
| **Squash-merged** | First verify `git rev-parse <branch>` == merged PR's `headRefOid` (no unmerged local commits). Only then run `branch -D <branch>` |
| **Open PR / Unmerged** | **Do NOT delete** worktree, local branch, or remote branch (deleting remote closes the PR) unless the user explicitly overrides |
| **Dirty / Untracked files** | **Never `--force` remove** without asking what to do with each untracked/modified file (discard, move, or commit) |
| **Inside worktree (`cwd`)** | Run all cleanup commands targeting the main repo (`git -C <main-repo> ...`) so the shell is not stranded in a deleted directory |
| **Remote branch still exists** | Only delete (`git push origin --delete <branch>`) if the PR is merged AND user approved remote deletion |

## Rationalizations to Reject

| Excuse | Reality |
|--------|---------|
| "User is tired / in a rush, I'll skip docs for tomorrow" | Docs deferred to tomorrow never happen. Audit and draft them now; let the user choose whether to defer. |
| "Ticket status update is obviously safe, I'll do it first" | External state mutations are visible to the team. Always confirm at the gate. |
| "Ticket is already updated, skip logging progress to the vault" | Jira/Linear tracks team state; `~/secondbrain` / `~/bfx/docs/okf-me` tracks your own record and reviews. Always draft the progress entry. |
| "I'll log a Benefex ticket in `~/secondbrain` (or a personal ticket in `okf-me`)" | Always route by workspace: `~/projects/**` → `~/secondbrain`, `~/bfx/**` → `~/bfx/docs/okf-me`. |
| "I'll tidy up the rest of today's daily note in `okf-me` while I'm there" | Human-authored notes in `okf-me` are never rewritten or reformatted — only prepend the approved log entry. |
| "It's squash-merged so I'll just run `git branch -D`" | Without verifying `HEAD == headRefOid`, `-D` can silently destroy unpushed local commits. |
| "PR is open, user said clean up, so I'll remove the worktree" | Removing an active PR's worktree or remote branch disrupts review/CI or closes the PR. Warn and confirm. |
| "I'll append to `log.md`" | OKF `log.md` is newest-first — prepend, never append. |

## Red Flags — STOP

- About to call `save_issue`, `save_comment`, `gh issue close`, `git push --delete`, or write to `~/secondbrain` or `~/bfx/docs/okf-me` before showing the Confirmation Gate
- About to run `git worktree remove --force` or `git branch -D` without verifying merge state and user approval
- Mixing vaults (`~/bfx/**` logged to `~/secondbrain` or `~/projects/**` logged to `~/bfx/docs/okf-me`)
- Copying content from `~/bfx/docs/okf-me` into `~/bfx/docs/okf/`, commits, PRs, Jira comments, or external services, or attempting to push `okf-me`
- Adding `generated:` to a daily journal note in `okf-me` or rewriting existing human-authored text
- Skipping `CLAUDE.md`, `docs/`, or knowledge bundles without reading them against the shipped diff
- Committing directly to `main` after a PR merge
