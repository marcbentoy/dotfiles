---
name: marc-done-session
description: Use for /mds or when wrapping up a general coding, debugging, refactoring, research, or chore session not closely tied to a ticket, or when asked to wrap up the session, capture learnings/docs/knowledge updates, and clean up workspace state.
---

# Marc Done — Session (`/mds`)

## Overview

General sessions (chores, debugging, refactors, research, ad-hoc fixes) leave behind valuable learnings, doc drift, loose follow-ups, and stray git state. Wrap them up cleanly without losing context or mutating external/git state unasked.

**Core principle:** Route to `marc-done-ticket` whenever a ticket is involved; otherwise inspect first, draft local doc/knowledge updates, capture loose ends, and **never push, create issues, or run destructive git cleanup without explicit user confirmation.**

**Alias:** `/mds`

## Step 0: Ticket Detection & Routing (Mandatory First Check)

Before running the general session wrap-up, check whether this session is tied to a ticket or issue:
- Branch name contains a ticket/issue key (e.g. `VIN-123`, `PROJ-45`, `fix/88-...`)
- Recent commits or an open/merged PR reference a ticket/issue
- Conversation history or user prompt mentions a specific ticket/issue

**If a related ticket is detected → STOP here and immediately follow `marc-done-ticket` instead.** Do not run both skills.

## The Four Phases (Strict Order)

### Phase 1: Inspect Session State (Read-Only)

Gather facts across all four surfaces before changing anything:

1. **Git & workspace state** — determine:
   - Whether `cwd` is inside a linked worktree (`git worktree list`, `git rev-parse --git-common-dir`)
   - Working tree cleanliness (`git status --short` — note modified AND untracked/scratch files)
   - Current branch, base branch, unpushed commits, stashes (`git stash list`), and PR state if any (`gh pr view` — check `headRefOid` vs `git rev-parse HEAD` if squash-merged)
   - Diff of what changed during the session
2. **Code documentation** — check `CLAUDE.md`, `AGENTS.md`, `README.md`, and `docs/**` for anything invalidated by session changes or newly discovered gotchas/conventions.
3. **Knowledge bundle** — detect `okf-base.yaml` or `knowledge/index.md` (if absent, mark `N/A` — never scaffold one unasked). Check if architectural findings, module/schema changes, or new troubleshooting playbooks from this session belong in the bundle.
4. **Follow-ups & loose ends** — list unfinished TODOs, unrelated bugs/flaky tests noticed during the session, or scratch files/scripts (`*.tmp`, debug scripts) that need a decision.
5. **Second brain daily note** — check if `~/secondbrain/dailynotes/YYYY-MM-DD.md` (today's local date) exists and has a `# Logs` section (if `~/secondbrain` is absent, mark `N/A`).

### Phase 2: Draft Local Doc & Knowledge Updates

Never skip or silently punt doc/knowledge updates just because the session was ad-hoc or the user is signing off.

- **Code documentation:** Draft concrete edits for docs affected by the session's changes or newly uncovered pitfalls (keep `CLAUDE.md`/`AGENTS.md` concise; put detailed troubleshooting in `docs/`).
- **Knowledge bundle (when detected):** Follow `okf-open-knowledge-format` rules:
  - Read `okf-base.yaml` first; update affected concept/playbook files while preserving required YAML frontmatter (e.g. `type`, `title`, `description`, `status`).
  - Sync `index.md` if concepts were added or changed in scope (no frontmatter in `index.md`, except optional `okf_version` in root `index.md`).
  - **Prepend** a newest-first entry to `log.md` (no frontmatter in `log.md`).
- **Where edits go (keyed to git lifecycle):**
  - **Active unmerged branch:** Apply or stage edits locally; **ask before pushing** if a PR has running CI or approvals.
  - **Already merged or on `main`:** Never commit directly to protected `main` unasked. Draft concrete edits for a small follow-up branch (`docs/session-wrap-up-<topic>`) or present the exact proposed diff for approval.
- **Second brain log entry (when `~/secondbrain` exists):** Draft a short personal log entry for `~/secondbrain/dailynotes/YYYY-MM-DD.md` under `# Logs` (do **not** write it until confirmed at the gate):
  - **Placement:** Prepend newest-first directly under `# Logs` (separated by a blank line from the entry below).
  - **Format:** Local 24-hour time in brackets, a short title bullet, and 1–3 tab-indented sub-bullets:
    ```markdown
    [HH:MM]
    - Short plain title
    	- One short sentence in simple, everyday words.
    	- Optional second short sentence (no jargon or file paths).
    ```
  - **Tone:** As short and simple as possible — write for a non-technical personal journal, not an engineering changelog. Use `[[Project Name]]` wikilinks naturally when referencing a project.
- If a surface genuinely needs no changes, record it explicitly as `Up to date` (not skipped).

### Phase 3: Confirmation Gate (Mandatory)

**STOP before ANY push, issue creation, or destructive git command.** Present one concise wrap-up summary covering every surface:

| Surface | Status / Proposed Action |
|---------|--------------------------|
| **Code docs** | Files updated locally / follow-up branch / `Up to date` |
| **Knowledge bundle** | Concepts/playbooks + `index.md` + `log.md` updated / `Up to date` / `N/A` |
| **Follow-ups & scratch** | Open TODOs / noticed bugs (offer to file issue or leave as note) + each untracked/scratch file (discard / move / keep) |
| **Second brain** | Exact drafted `[HH:MM]` entry to prepend under `# Logs` in `~/secondbrain/dailynotes/YYYY-MM-DD.md` (or `N/A`) |
| **Git cleanup** | Target `main` sync, worktree removal, local/remote branch deletion (only if merged or explicitly abandoned) |

Ask the user to approve (or adjust) the actions in a single prompt.

### Phase 4: Execute Approved Actions

Only after explicit user approval:

1. **Doc/knowledge follow-up** (if approved): Commit/push on the active branch or create the small `docs/...` follow-up branch & PR.
2. **Follow-up issues** (if approved): File tracking issues only for items the user explicitly opted to track.
3. **Second brain log** (if approved): Prepend the approved `[HH:MM]` entry directly under `# Logs` in `~/secondbrain/dailynotes/YYYY-MM-DD.md` (if today's note doesn't exist yet, only create it if approved).
4. **Git & worktree cleanup (keyed to lifecycle state):**

| Lifecycle State | Safe Cleanup Action |
|-----------------|---------------------|
| **Merged (regular)** | From main repo (`git -C <main-repo>`): `fetch --prune`, fast-forward `main`, `worktree remove`, `worktree prune`, `branch -d <branch>` |
| **Squash-merged** | First verify `git rev-parse <branch>` == merged PR's `headRefOid` (no unmerged local commits). Only then run `branch -D <branch>` |
| **Open PR / Unmerged work** | **Do NOT delete** worktree, local branch, or remote branch unless the user explicitly confirms discarding/overriding |
| **Dirty / Untracked files** | **Never `--force` remove** without asking what to do with each untracked/modified file |
| **Inside worktree (`cwd`)** | Run all cleanup commands targeting the main repo (`git -C <main-repo> ...`) so the shell is not stranded in a deleted directory |

## Rationalizations to Reject

| Excuse | Reality |
|--------|---------|
| "It's just an ad-hoc session, skip docs and knowledge bundle" | Ad-hoc debugging uncovers the highest-value gotchas. Audit and draft updates now; let the user decide whether to defer. |
| "User ran `/mds` so I shouldn't check for a ticket" | Users often say "wrap up session" while on a ticket branch. Always run Step 0 and route to `marc-done-ticket` when a ticket exists. |
| "It's squash-merged so `git branch -D` is fine" | Without verifying `HEAD == headRefOid`, `-D` can destroy unpushed local commits. |
| "I'll append to `knowledge/log.md`" | OKF `log.md` is newest-first — prepend, never append. |
| "I'll write a detailed technical changelog in `~/secondbrain`" | Second brain is a personal daily journal, not a technical log — keep it ultra-short, plain, and non-technical. |

## Red Flags — STOP

- Continuing with `marc-done-session` after spotting a ticket ID in the branch name, commits, PR, or conversation (must route to `marc-done-ticket`)
- Calling `gh issue create`, `git push`, `git worktree remove --force`, `git branch -D`, or writing to `~/secondbrain` before showing the Confirmation Gate
- Skipping `CLAUDE.md`, `docs/`, or `knowledge/` without auditing them against session learnings
- Committing directly to `main` unasked
