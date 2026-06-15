---
name: review-and-ship
description: Implement changes, use `/review-bugbot` before pushing, fix critical issues, then handle the full Git + GitHub workflow — branch, commit, push, PR. Use when the user wants to ship with validation, says "review and ship", "ship after review", "run bugbot then push", "review before PR", or asks to implement a feature/fix and submit it only after a Bugbot pass. Prefer this over `ship` when code quality review is expected before the PR goes up.
---

# Review and Ship

Your job is to implement the requested changes, **validate them with `/review-bugbot` before pushing**, then handle the full Git + GitHub workflow autonomously.

Bugbot runs locally before push. If you open a PR with the same diff, [Bugbot on GitHub recognizes the prior review and skips re-reviewing it](https://cursor.com/blog/bugbot-updates-june-2026#run-bugbot-before-you-push).

## Before you start

Check for uncommitted changes that predate the current task. If there are any, ask the user whether to include them or stash them first.

Then confirm you're on `main` (or `master`) and up to date:

```bash
git fetch origin
git status
```

If you're not on main, ask the user before continuing.

## Two paths

Check whether there's already an open PR for the current branch:

```bash
gh pr view --json url,title 2>/dev/null
```

- **No open PR** → follow Path A (new branch + review + PR)
- **Open PR exists** → follow Path B (update + review + push)

---

## Path A: New branch, review, and PR

### 1. Implement the changes
Read relevant files to understand context, then apply all modifications. Follow the existing code style.

### 2. Run tests (if they exist)
Run them and fix failures before continuing.

### 3. Create a feature branch
```bash
git checkout -b <type>/<short-kebab-description>
```

Branch type convention:
- `feat/` — new features
- `fix/` — bug fixes
- `refactor/` — refactors
- `chore/` — infra/config/docs changes

### 4. Stage and commit
Stage only relevant files — avoid blindly `git add .`.

Write commits using [Conventional Commits](https://www.conventionalcommits.org/):
```
feat: add user authentication endpoint
fix: correct pagination offset in list query
refactor: extract db logic into repository layer
```

Multiple focused commits are better than one giant commit when changes are logically distinct.

### 5. Run `/review-bugbot` (before push)

Use the `/review-bugbot` skill on the current repository **before** pushing. This is the pre-push validation gate and should review the branch changes against the default/base branch.

Follow `/review-bugbot` for the exact Cursor Bugbot invocation, fallback behavior, and findings summary format. Do not duplicate those implementation details here.

**Fix critical and high-severity findings before pushing.** After substantive fixes, run `/review-bugbot` again on the updated diff. Skip re-review for trivial nits (typos, formatting) unless the user asks.

Do not push until `/review-bugbot` passes or only low-severity / style findings remain. If unresolved critical issues remain, stop and report them — do not open the PR.

### 6. Push
```bash
git push -u origin <branch-name>
```

### 7. Write the PR description
Generate the body and save it to `/tmp/pr_body.md` **before** creating the PR:

```markdown
## What

One paragraph: what changed and why. If there's evidence of the problem being solved (error messages, screenshots, issue links), include it here.

## Changes

- Bullet list of meaningful changes — mention file names, function names, and the reasoning behind each.

## Flow

A simple diagram or sequence showing the new flow of information. Can be a few bullets or a short ASCII diagram.

## Review

- Bugbot: reviewed locally before push (<finding count or "no issues">)
```

Be specific. Don't write generic placeholders.

### 8. Open the PR
```bash
gh pr create \
  --title "<type>: <concise title>" \
  --body "$(cat /tmp/pr_body.md)" \
  --base main
```

Because Bugbot already reviewed this diff locally, GitHub Bugbot should recognize it and skip a duplicate review.

---

## Path B: Updating an existing PR

### 1. Implement the changes
### 2. Run tests if they exist
### 3. Stage, commit, and push
```bash
git add <relevant files>
git commit -m "<type>: <what changed>"
```

### 4. Run `/review-bugbot` (before push)
Same process as Path A step 5. Use `/review-bugbot`, fix critical/high findings, then push:

```bash
git push
```

### 5. Refresh the PR description
Re-read the existing description and update it to reflect the current state, including the latest Bugbot result in the Review section. Use:

```bash
gh pr edit --body "$(cat /tmp/pr_body.md)"
```

---

## Wrap up

After creating or updating the PR, report:
- Branch name
- Bugbot summary (findings count and severity breakdown)
- PR URL
- Brief summary of what was implemented

## Constraints
- Never force-push
- Never commit directly to `main` or `master`
- If `gh` CLI is not available: `brew install gh`
- If tests exist, run them and fix failures before committing
- Do not skip the Bugbot review step — it is the core difference from `ship`
- Do not push with unresolved critical Bugbot findings unless the user explicitly overrides
