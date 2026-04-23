---
name: ship
description: Implement changes and handle the full Git + GitHub workflow autonomously — create feature branch, commit with Conventional Commits, push, and open a structured PR. Use when ready to ship a feature, fix, or refactor.
---

# Ship

Your job is to implement the requested changes, then handle the full Git + GitHub workflow autonomously.

## Objective

Implement the changes described in the user's instruction. 

If the current branch already has a correspondent opened PR just update the PR with the new changes and review the PR description.

If there is not an opened PR related with the current changes then:
1. Create a feature branch with a descriptive name
2. Stage and commit all changes with conventional commits
3. Push the branch to origin
4. Open a Pull Request
5. Write a detailed PR description

## Step-by-step workflow for a new branch and a new PR

### 1. Understand the codebase first
- Read relevant files to understand context before making changes
- Check the current branch to confirm you're on `main` (or `master`)

### 2. Implement the changes
- Apply all necessary modifications to fulfill the instruction
- Follow the existing code style and conventions of the project

### 3. Create a feature branch
Run in terminal:
```bash
git checkout -b <type>/<short-kebab-description>
```
Branch naming convention:
- `feat/` for new features
- `fix/` for bug fixes
- `refactor/` for refactors
- `chore/` for infra/config changes

### 4. Stage and commit
- Use `git add` only on relevant files (avoid `git add .` blindly)
- Write commits using Conventional Commits:
  - `feat: add user authentication endpoint`
  - `fix: correct pagination offset in list query`
  - `refactor: extract db logic into repository layer`
- Make as many commits as semantically appropriate (don't squash everything into one)

### 5. Push the branch
```bash
git push -u origin <branch-name>
```

### 6. Open the Pull Request
Use the GitHub CLI:
```bash
gh pr create \
  --title "<type>: <concise title>" \
  --body "$(cat /tmp/pr_body.md)" \
  --base main
```

### 7. Write the PR description
Before creating the PR, generate the body and save to `/tmp/pr_body.md` with this structure:
```markdown
## What

<!-- One paragraph explaining WHAT changed and WHY. If available in the context, adds evidences of the current state/problem that is beeing solved -->

## Changes

<!-- Bullet list of the meaningful changes made -->

## Flow

<!-- Simple diagram resuming the changes or the new flow of information  -->
- 

```

Do not add additional notes

Fill in all sections based on the actual changes made. Be specific — mention file names, function names, and reasoning. Do not write generic placeholders.

### 8. Report back
After the PR is created, output:
- The branch name
- The PR URL
- A summary of what was implemented

## Constraints
- Never force-push
- Never commit directly to `main` or `master`
- If `gh` CLI is not available, instruct the user to install it with `brew install gh`
- If there are unstaged changes from before the task, ask the user whether to include them or stash them first
- If tests exist in the project, run them before committing and fix failures before proceeding
- If there is a opened PR for the current branch then update the branch and the pr description with the new changes
