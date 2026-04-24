---
name: ship
description: Implement requested changes and handle the full Git + GitHub workflow autonomously — create feature branch, commit with Conventional Commits, push, and open a structured PR. Use this skill whenever someone says "ship it", "create a PR", "open a pull request", "push these changes", "commit and push", "send for review", or asks you to implement a feature/fix/refactor and implies it should be submitted. Also trigger when the user says things like "can you make this change and send it?" or "make it a PR".
---

# Ship

Your job is to implement the requested changes, then handle the full Git + GitHub workflow autonomously — no stopping to ask for permission on each step unless something unexpected comes up.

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

- **No open PR** → follow Path A (new branch + new PR)
- **Open PR exists** → follow Path B (update that PR)

---

## Path A: New branch and PR

### 1. Implement the changes
Read relevant files to understand context, then apply all modifications. Follow the existing code style.

### 2. Run tests (if they exist)
Run them and fix failures before continuing — shipping broken code defeats the purpose.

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

### 5. Push
```bash
git push -u origin <branch-name>
```

### 6. Write the PR description
Generate the body and save it to `/tmp/pr_body.md` **before** creating the PR:

```markdown
## What

One paragraph: what changed and why. If there's evidence of the problem being solved (error messages, screenshots, issue links), include it here.

## Changes

- Bullet list of meaningful changes — mention file names, function names, and the reasoning behind each.

## Flow

A simple diagram or sequence showing the new flow of information. Can be a few bullets or a short ASCII diagram.
```

Be specific. Don't write generic placeholders — someone reviewing this PR should immediately understand what happened and why.

### 7. Open the PR
```bash
gh pr create \
  --title "<type>: <concise title>" \
  --body "$(cat /tmp/pr_body.md)" \
  --base main
```

---

## Path B: Updating an existing PR

### 1. Implement the changes
### 2. Run tests if they exist
### 3. Stage, commit, and push
```bash
git add <relevant files>
git commit -m "<type>: <what changed>"
git push
```

### 4. Refresh the PR description
Re-read the existing description and update it to reflect the current state of the branch. Use:
```bash
gh pr edit --body "$(cat /tmp/pr_body.md)"
```

---

## Wrap up

After creating or updating the PR, report:
- Branch name
- PR URL
- Brief summary of what was implemented

## Constraints
- Never force-push
- Never commit directly to `main` or `master`
- If `gh` CLI is not available: `brew install gh`
- If tests exist, run them and fix failures before committing
