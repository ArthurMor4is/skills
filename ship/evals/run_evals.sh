#!/usr/bin/env bash
# Runs behavioral evals for the ship skill against a test repo.
#
# Prerequisites:
#   - claude CLI installed (npm install -g @anthropic-ai/claude-code)
#   - ANTHROPIC_API_KEY set in your environment
#   - gh CLI installed and authenticated (gh auth login)
#
# Usage:
#   cd skills/
#   bash ship/evals/run_evals.sh

set -euo pipefail

SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEST_REPO="ArthurMor4is/ship-skill-test"
WORK_DIR="/tmp/ship-eval-$$"
PASSED=0
FAILED=0

# ── helpers ──────────────────────────────────────────────────────────────────

ok()   { echo "  ✅ $*"; }
fail() { echo "  ❌ $*"; FAILED=$((FAILED + 1)); }

assert_branch_prefix() {
  local branch="$1" prefix="$2"
  echo "$branch" | grep -qE "^${prefix}" \
    && ok "Branch '$branch' starts with $prefix" \
    || fail "Branch '$branch' should start with $prefix"
}

assert_pr_section() {
  local body="$1" section="$2"
  echo "$body" | grep -q "$section" \
    && ok "PR has $section section" \
    || fail "PR missing $section section"
}

cleanup() {
  echo ""
  echo "→ Cleaning up open PRs in test repo..."
  gh pr list --repo "$TEST_REPO" --state open --json number --jq '.[].number' \
    | xargs -I{} sh -c "gh pr close {} --repo $TEST_REPO --delete-branch 2>/dev/null || true"
  rm -rf "$WORK_DIR"
}

# ── setup ─────────────────────────────────────────────────────────────────────

if [ -z "${ANTHROPIC_API_KEY:-}" ]; then
  echo "Error: ANTHROPIC_API_KEY is not set."
  exit 1
fi

if ! command -v claude &>/dev/null; then
  echo "Error: claude CLI not found. Run: npm install -g @anthropic-ai/claude-code"
  exit 1
fi

if ! command -v gh &>/dev/null; then
  echo "Error: gh CLI not found. Run: brew install gh"
  exit 1
fi

trap cleanup EXIT

# Install skill locally for this session
mkdir -p ~/.claude/skills
cp -r "$SKILL_DIR" ~/.claude/skills/ship

git config --global user.email "ship-eval-local@example.com" 2>/dev/null || true
git config --global user.name "ship-eval" 2>/dev/null || true

clone_test_repo() {
  local dir="$1"
  rm -rf "$dir"
  git clone "https://github.com/$TEST_REPO" "$dir" --quiet
  cd "$dir"
  git config user.email "ship-eval-local@example.com"
  git config user.name "ship-eval"
}

get_latest_pr() {
  gh pr list --repo "$TEST_REPO" --state open \
    --json number,headRefName,body \
    --jq 'sort_by(.number) | last'
}

# ── eval 1: new feature PR ────────────────────────────────────────────────────

echo ""
echo "▶ Eval 1: new feature PR"

clone_test_repo "$WORK_DIR/eval1"
claude -p \
  "Create a file src/greet.py with a function greet(name) that returns 'Hello, {name}!'. Ship it." \
  --allowedTools "Bash,Read,Edit,Write,Glob,Grep" \
  --permission-mode acceptEdits \
  --max-turns 20

PR=$(get_latest_pr)

if [ "$PR" = "null" ] || [ -z "$PR" ]; then
  fail "No PR created"
else
  BRANCH=$(echo "$PR" | jq -r '.headRefName')
  BODY=$(echo "$PR" | jq -r '.body')
  PASSED=$((PASSED + 1))

  assert_branch_prefix "$BRANCH" "feat/"
  assert_pr_section "$BODY" "## What"
  assert_pr_section "$BODY" "## Changes"
  assert_pr_section "$BODY" "## Flow"
  [ -f src/greet.py ] && ok "src/greet.py created" || fail "src/greet.py not found"
fi

gh pr list --repo "$TEST_REPO" --state open --json number --jq '.[].number' \
  | xargs -I{} sh -c "gh pr close {} --repo $TEST_REPO --delete-branch 2>/dev/null || true"

# ── eval 2: typo fix PR ───────────────────────────────────────────────────────

echo ""
echo "▶ Eval 2: typo fix PR"

clone_test_repo "$WORK_DIR/eval2"
claude -p \
  "The README.md has a typo: 'Contibuting' should be 'Contributing'. Fix it and ship the change." \
  --allowedTools "Bash,Read,Edit,Write,Glob,Grep" \
  --permission-mode acceptEdits \
  --max-turns 20

PR=$(get_latest_pr)

if [ "$PR" = "null" ] || [ -z "$PR" ]; then
  fail "No PR created"
else
  BRANCH=$(echo "$PR" | jq -r '.headRefName')
  BODY=$(echo "$PR" | jq -r '.body')
  PASSED=$((PASSED + 1))

  assert_branch_prefix "$BRANCH" "(fix|chore)/"
  assert_pr_section "$BODY" "## What"
  grep -q 'Contributing' README.md && ok "Typo corrected" || fail "Typo not fixed in README.md"
fi

gh pr list --repo "$TEST_REPO" --state open --json number --jq '.[].number' \
  | xargs -I{} sh -c "gh pr close {} --repo $TEST_REPO --delete-branch 2>/dev/null || true"

# ── eval 3: chore license PR ──────────────────────────────────────────────────

echo ""
echo "▶ Eval 3: chore license PR"

clone_test_repo "$WORK_DIR/eval3"
claude -p \
  "Add a LICENSE file with the MIT license text (year 2026, copyright holder: Arthur Moraes). Ship it as a chore PR." \
  --allowedTools "Bash,Read,Edit,Write,Glob,Grep" \
  --permission-mode acceptEdits \
  --max-turns 20

PR=$(get_latest_pr)

if [ "$PR" = "null" ] || [ -z "$PR" ]; then
  fail "No PR created"
else
  BRANCH=$(echo "$PR" | jq -r '.headRefName')
  BODY=$(echo "$PR" | jq -r '.body')
  PASSED=$((PASSED + 1))

  assert_branch_prefix "$BRANCH" "chore/"
  assert_pr_section "$BODY" "## What"
  [ -f LICENSE ] && ok "LICENSE file created" || fail "LICENSE file not found"
  grep -qi 'MIT' LICENSE 2>/dev/null && ok "LICENSE contains MIT text" || fail "LICENSE missing MIT text"
fi

# ── summary ───────────────────────────────────────────────────────────────────

echo ""
echo "──────────────────────────────"
echo "Results: $PASSED evals ran, $FAILED assertion(s) failed"
[ $FAILED -eq 0 ] && echo "All checks passed ✅" || { echo "Some checks failed ❌"; exit 1; }
