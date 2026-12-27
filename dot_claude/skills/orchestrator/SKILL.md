---
name: orchestrator
description: Use before running a long or ongoing shell command (dev server, log tail, build, full test run, install, deploy, anything likely over 30 seconds or about to be backgrounded), before any dispatch with the Agent tool, and whenever work goes to another agent — a code reviewer, an implementer, parallel tasks, a plan's workers — in any project. Applies even when a brief or another skill (requesting-code-review, subagent-driven-development, dispatching-parallel-agents) already says how to dispatch, and to workers that need their own child agents.
---

# Orchestrator

## Overview

Every delegated agent runs as its own visible Claude Code session in a Rex tab, so Hernan can watch it, steer it and answer its prompts. **Rex tabs replace the built-in Agent tool for all delegated work**, at every depth: orchestrator → worker → the worker's own reviewer or helpers.

The Agent tool stays fine only for quick read-only lookups (search, read a page). Anything that builds, edits, commits, reviews, or runs for more than a minute goes in a Rex tab.

## When another skill says "dispatch a subagent"

Skills such as `superpowers:requesting-code-review`, `superpowers:subagent-driven-development` and `superpowers:dispatching-parallel-agents` describe dispatching with the Agent tool. Keep their **content** (the reviewer template, the task prompt, the review package) and change only the **transport**: write that prompt to a brief file and launch it with the Rex line below. Then read its report file instead of waiting for a tool result.

## Workdirs

Every worker that changes a git repo gets its own worktree at `~/Developer/worktrees/<repo>/<topic>`, on branch `feat/<topic>` or `fix/<topic>`. The orchestrator creates it before launching:

```sh
git -C ~/Developer/<repo> worktree add ~/Developer/worktrees/<repo>/<topic> -b feat/<topic> main
```

- `-c` is always the worker's worktree, never `~/Developer` or the main checkout.
- One builder per worktree. A reviewer runs in the worktree it reviews, read-only.
- No git changes to make (research, docs outside a repo): `-c` is the project's own folder, still never `~/Developer` itself.
- Worktrees already at another path stay there until merged; use this layout for new ones.

## Launching an agent

1. Write the instructions to a brief file in your scratchpad (e.g. `<scratchpad>/agent-review.md`), using the brief template below.
2. Launch it, keeping the prompt short:

```sh
rex run -c /Users/hernangonzalez/Developer/worktrees/<repo>/<topic> --label review-r2 --focus=false -- \
  claude --model opus --permission-mode auto "Read /abs/scratchpad/agent-review.md and follow it."
```

- `--permission-mode auto` always (acceptEdits still prompts for every command).
- Model per task: **opus** for architecture, contracts, reviews and hard judgment; **sonnet** for well-specified implementation; **haiku** for mechanical chores.
- Start agents in the session that holds your own pane: no `-s`, no `rex new`. One project, one session, with the orchestrator and its agent tabs side by side. Make a new session only when Hernan asks for one.
- Write each `rex run` line out in full. Don't build them in a zsh loop (`set -- $x` doesn't split words there), and don't inline the brief with `$(cat …)` (it reaches the agent as just the file name).
- Target sessions by **ID**, not label: agents rename their sessions.

## Brief template

Every brief has these parts, in this order. The **Agents** section is required, word for word: it is what carries this rule to the worker's own children.

```markdown
# Task: <name>

Workdir: <abs worktree path>, branch `<branch>` (stay on it).
First run `pwd` and `git branch --show-current`. If either differs, stop and say so in the report.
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

## Shell workers

Long or ongoing shell commands get their own Rex tab too, so Hernan can watch them: dev servers, log tails, builds, full test runs, installs, deploys, anything likely to take over 30 seconds. Use a tab instead of the Bash tool's `run_in_background`. Quick commands (`git status`, searches, file reads) stay in the Bash tool.

```sh
rex window new "Tests" -c /abs/workdir --keep-open --focus=false --json -- npm test
```

- Save `window_id` and `block_ids[0]` from the JSON.
- Pipes, loops and `&&` need a shell: `-- zsh -c '...'`. A single quoted string is taken as a program name and exits 127.
- Commands that end: `rex wait --for 10m <block>` returns the exit code. Then read the output with `rex capture -b <block> --trim`.
- Servers and tails: don't wait for them to end. Capture the output to confirm they are ready.
- Success and output read: close the tab with `rex window close <window>`. Leave failures and running servers open, and say so.
- On the Pi: `rex -S pi …`, creating a session first if `rex -S pi ls` is empty.
- No `REX_BLOCK` in the environment means this isn't a Rex terminal: use the Bash tool as usual.

## Following and closing

- Read progress with `rex capture -s <session-id> -b <block> --trim`, and results from the report file and `git log`. A Monitor on the report file or on new commits beats polling.
- Once an agent's report has been read and reviewed, close its tab: `rex window close -s <session-id> <window>`. Don't leave sessions hanging.
- Once a branch is merged, remove its worktree and branch without asking: `git -C ~/Developer/<repo> worktree remove <path>`, then `git -C ~/Developer/<repo> branch -d <branch>`. If git refuses (uncommitted or unmerged work), don't force it: tell Hernan.

## Red flags

| Thought | Do this instead |
|---|---|
| "The review skill says dispatch a subagent with the Agent tool" | Same prompt, Rex transport |
| "It's just a reviewer, read-only, it's fine hidden" | Reviews are delegated work: Rex tab |
| "I'm a worker, the orchestrator handles Rex" | The rule applies at every depth |
| "Backgrounding is faster" | Hernan can't see or steer it: Rex tab |
| "I'll launch it from `~/Developer`, it can `cd`" | Create the worktree first and pass it to `-c` |
| "The brief didn't mention Rex" | This skill applies anyway; add the Agents section to any brief you write |
