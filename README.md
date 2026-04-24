# skills

Personal collection of agent skills for Claude Code and compatible AI agents.

## Installing a skill

### Via Vercel Skills CLI (recommended)

```bash
npx skills add ArthurMor4is/skills/ship
```

### Manually

Copy the skill folder to your agent's skills directory:

```bash
# Cross-client standard path
cp -r ship ~/.agents/skills/

# Claude Code
cp -r ship ~/.claude/skills/

# Cursor
cp -r ship ~/.cursor/skills/
```

## Available skills

| Skill | Description |
|-------|-------------|
| [ship](./ship/SKILL.md) | Implement changes and handle the full Git + GitHub workflow — branch, commit, push, PR |

## Compatibility

These skills follow the [Agent Skills](https://agentskills.io) open standard and work with Claude Code, Cursor, GitHub Copilot, and 40+ compatible agents.

## Contributing

If you want to change a skill, run its evals before opening a PR to make sure the behavior is still correct.

Each skill that has evals includes a `run_evals.sh` script. For the `ship` skill:

```bash
# Prerequisites: claude CLI, gh CLI, ANTHROPIC_API_KEY in your environment
bash ship/evals/run_evals.sh
```

The script runs the skill against a real test repo and checks branch naming, commit format, and PR description structure. CI only validates the SKILL.md schema — the behavioral tests are intentionally manual to avoid API costs.
