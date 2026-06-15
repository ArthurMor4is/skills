# skills

Personal collection of agent skills for Claude Code and compatible AI agents.

## Installing skills

### Via Vercel Skills CLI (recommended)

Install **all skills** from this repository:

```bash
npx skills add ArthurMor4is/skills
```

Preview what's available without installing:

```bash
npx skills add ArthurMor4is/skills --list
```

Install a specific skill only:

```bash
npx skills add ArthurMor4is/skills --skill ship
npx skills add ArthurMor4is/skills --skill review-and-ship
```

Install all skills globally, without prompts (CI-friendly):

```bash
npx skills add ArthurMor4is/skills --all
```

### Manually

Copy the skill folders you want to your agent's skills directory:

```bash
# Cross-client standard path
cp -r ship review-and-ship ~/.agents/skills/

# Claude Code
cp -r ship review-and-ship ~/.claude/skills/

# Cursor
cp -r ship review-and-ship ~/.cursor/skills/
```

## Available skills

| Skill | Description |
|-------|-------------|
| [ship](./ship/SKILL.md) | Implement changes and handle the full Git + GitHub workflow — branch, commit, push, PR |
| [review-and-ship](./review-and-ship/SKILL.md) | Same as `ship`, but uses `/review-bugbot` locally before push so GitHub Bugbot skips duplicate review |

## Compatibility

These skills follow the [Agent Skills](https://agentskills.io) open standard and work with Claude Code, Cursor, GitHub Copilot, and 40+ compatible agents.

`review-and-ship` delegates pre-push code review to `/review-bugbot`. Requires Cursor 3.7+ (or cursor.com/agents). See [Bugbot pre-push review](https://cursor.com/blog/bugbot-updates-june-2026#run-bugbot-before-you-push).

## Contributing

If you want to change a skill, run its evals before opening a PR to make sure the behavior is still correct.

Each skill that has evals includes a `run_evals.sh` script. For the `ship` skill:

```bash
# Prerequisites: claude CLI, gh CLI, ANTHROPIC_API_KEY in your environment
bash ship/evals/run_evals.sh
```

The script runs the skill against a real test repo and checks branch naming, commit format, and PR description structure. CI only validates the SKILL.md schema — the behavioral tests are intentionally manual to avoid API costs.
