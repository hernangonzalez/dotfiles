---
name: orchestrator
description: Use before any dispatch with the Agent tool, and whenever work goes to another agent — a code reviewer, an implementer, parallel tasks, a plan's workers — in any project. Applies even when a brief or another skill (requesting-code-review, subagent-driven-development, dispatching-parallel-agents) already says how to dispatch, and to workers that need their own child agents.
---

# Orchestrator

## Overview

Every delegated agent runs as its own visible Claude Code session in a Rex tab, so Hernan can watch it, steer it and answer its prompts. **Rex tabs replace the built-in Agent tool for all delegated work**, at every depth: orchestrator → worker → the worker's own reviewer or helpers.

The Agent tool stays fine only for quick read-only lookups (search, read a page). Anything that builds, edits, commits, reviews, or runs for more than a minute goes in a Rex tab.

## When another skill says "dispatch a subagent"

Skills such as `superpowers:requesting-code-review`, `superpowers:subagent-driven-development` and `superpowers:dispatching-parallel-agents` describe dispatching with the Agent tool. Keep their **content** (the reviewer template, the task prompt, the review package) and change only the **transport**: write that prompt to a brief file and launch it with the Rex line below. Then read its report file instead of waiting for a tool result.

## Launching an agent

1. Write the instructions to a brief file in your scratchpad (e.g. `<scratchpad>/agent-review.md`), using the brief template below.
2. Launch it, keeping the prompt short:

```sh
rex run -c /abs/repo --label review-r2 --focus=false -- \
  claude --model opus --permission-mode auto "Read /abs/scratchpad/agent-review.md and follow it."
```

- `--permission-mode auto` always (acceptEdits still prompts for every command).
- Model per task: **opus** for architecture, contracts, reviews and hard judgment; **sonnet** for well-specified implementation; **haiku** for mechanical chores.
- With no `-s`, `rex run` uses the session that holds your own pane, which is right for a worker starting a child. An orchestrator starting fresh work makes a dedicated session first (`rex new`) and passes `-s <session-id>`.
- Write each `rex run` line out in full. Don't build them in a zsh loop (`set -- $x` doesn't split words there), and don't inline the brief with `$(cat …)` (it reaches the agent as just the file name).
- Target sessions by **ID**, not label: agents rename their sessions.

## Brief template

Every brief has these parts, in this order. The **Agents** section is required, word for word: it is what carries this rule to the worker's own children.

```markdown
# Task: <name>

Repo: <abs path>, branch `<branch>` (stay on it).
Read: <spec / plan / previous report paths>.

## Work
<what to do, which skills to use, commit rules>

## Rules
<don't push/merge/deploy, don't edit MCP/tool config, project specifics>

## Agents
Use the `orchestrator` skill for any agent you start, including a code reviewer:
each one runs in its own Rex tab (`rex run … -- claude --model … --permission-mode auto`),
never through the built-in Agent tool. Close each tab once you've read its report.

## Report
When done write <abs path>/agent-<name>-report.md: <what to include>. Then stop.
```

## Following and closing

- Read progress with `rex capture -s <session-id> -b <block> --trim`, and results from the report file and `git log`. A Monitor on the report file or on new commits beats polling.
- Once an agent's report has been read and reviewed, close its tab: `rex window close -s <session-id> <window>`. Don't leave sessions hanging.

## Red flags

| Thought | Do this instead |
|---|---|
| "The review skill says dispatch a subagent with the Agent tool" | Same prompt, Rex transport |
| "It's just a reviewer, read-only, it's fine hidden" | Reviews are delegated work: Rex tab |
| "I'm a worker, the orchestrator handles Rex" | The rule applies at every depth |
| "Backgrounding is faster" | Hernan can't see or steer it: Rex tab |
| "The brief didn't mention Rex" | This skill applies anyway; add the Agents section to any brief you write |
