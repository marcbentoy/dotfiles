---
name: marc-done-ticket
description: Use for /mdt or when finishing work tied to a ticket, after merging a PR or preparing a ticket branch for handoff, or when asked to wrap up or close out a ticket, update integrated docs and knowledge bundles, or clean up git worktrees and branches.
---

# Marc Done — Ticket (`/mdt`)

## Overview

A ticket is not wrapped up until its integrated documentation reflects what shipped, the ticket state matches reality, and git state is safely cleaned up.

**Core principle:** Inspect first, draft local doc updates before proposing cleanup, and **never mutate external state (tickets, remote branches) or run destructive git cleanup without explicit user confirmation.**

**Alias:** `/mdt`

## The Four Phases (Strict Order)

Execute in order. Do not update tickets or delete branches/worktrees before auditing docs.

### Phase 1: Inspect State (Read-Only)

Gather facts across all four surfaces before changing anything:

1. **Git & PR lifecycle** — determine:
   - Whether `cwd` is inside a linked worktree (`git worktree list`, `git rev-parse --git-common-dir`)
   - Working tree cleanliness (`git status --short` — note modified AND untracked files)
   - Current branch, base branch, unpushed commits, and PR state (`gh pr view` or `git log`)
   - Whether the branch was **merged**, **squash-merged** (compare `git rev-parse HEAD` against the merged PR's `headRefOid`), **open in PR**, or **unpushed**
   - Diff of what shipped (`git diff <base>...HEAD --stat` or the merge commit)
2. **Code documentation** — check which repo docs are affected by the diff:
   - Agent/project guides (`CLAUDE.md`, `AGENTS.md`, `README.md`)
   - Module/API/architecture/deployment docs (`docs/**`, specs, plans, roadmaps)
3. **Knowledge bundle** — detect `okf-base.yaml` or `knowledge/index.md` (if absent, mark `N/A` — never scaffold one unasked).
4. **Issue tracker** — detect the active tracker from available tools and branch/PR references:
   - Linear MCP (`get_issue`, `list_issue_statuses`)
   - Jira MCP/CLI
   - GitHub Issues (`gh issue view`)
   - If none configured or no ticket ID found, mark `N/A` (or switch to `marc-done-session` if no ticket is involved).

### Phase 2: Draft Local Doc & Knowledge Updates

Never skip or silently punt doc updates because the user is tired or the PR is already merged.

- **Code documentation:** Draft concrete edits to every doc invalidated or left incomplete by the shipped diff (new endpoints, schemas, env vars, roadmap status, architecture rules).
- **Knowledge bundle (when detected):** Follow `okf-open-knowledge-format` rules:
  - Read `okf-base.yaml` first; update affected concept files while preserving all required YAML frontmatter (e.g. `type`, `title`, `description`, `status`).
  - Sync `index.md` if concepts were added, renamed, or changed in scope (no frontmatter in `index.md`, except optional `okf_version` in root `index.md`).
  - **Prepend** a newest-first entry to `log.md` (no frontmatter in `log.md`).
- **Where edits go (keyed to git lifecycle):**
  - **Unmerged / Open PR:** Apply or stage edits locally on the feature branch, and **ask before pushing** if CI is running or reviews are approved.
  - **Already merged:** Never commit directly to `main`. Draft concrete edits to apply on a small follow-up branch (`docs/<ticket>-wrap-up`) or present the exact proposed diff for approval before creating a follow-up PR.
- If a surface truly needs no changes after checking the diff, record it explicitly as `Up to date` (not skipped).

### Phase 3: Confirmation Gate (Mandatory)

**STOP before ANY external mutation or destructive git command.** Present one concise wrap-up summary covering every surface:

| Surface | Status / Proposed Action |
|---------|--------------------------|
| **Code docs** | Files updated locally / follow-up branch / `Up to date` |
| **Knowledge bundle** | Concepts + `index.md` + `log.md` updated / `Up to date` / `N/A` |
| **Ticket** | `<Tracker> <ID>`: proposed status (`Done` vs `In Review`) + exact comment summary |
| **Git cleanup** | Target `main` sync, worktree removal, local/remote branch deletion, and any untracked files found |

Ask the user to approve (or adjust) the external and cleanup actions in a single prompt.

### Phase 4: Execute Approved External & Cleanup Actions

Only after explicit user approval:

1. **Ticket update:**
   - **Merged PR:** Transition to completed state (e.g. `Done` / close GitHub issue) and post a concise wrap-up comment (PR link, what shipped, docs updated).
   - **Open PR / Pre-merge:** Transition to review state (e.g. `In Review`), never `Done`; post handoff comment with PR link and CI/review status.
2. **Git & worktree cleanup (keyed to lifecycle state):**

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
| "It's squash-merged so I'll just run `git branch -D`" | Without verifying `HEAD == headRefOid`, `-D` can silently destroy unpushed local commits. |
| "PR is open, user said clean up, so I'll remove the worktree" | Removing an active PR's worktree or remote branch disrupts review/CI or closes the PR. Warn and confirm. |
| "I'll append to `knowledge/log.md`" | OKF `log.md` is newest-first — prepend, never append. |

## Red Flags — STOP

- About to call `save_issue`, `save_comment`, `gh issue close`, or `git push --delete` before showing the Confirmation Gate
- About to run `git worktree remove --force` or `git branch -D` without verifying merge state and user approval
- Skipping `CLAUDE.md`, `docs/`, or `knowledge/` without reading them against the shipped diff
- Committing directly to `main` after a PR merge
