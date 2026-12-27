---
name: product-benchmark
description: Use when asked to find apps or products similar to one being built, benchmark or compare it with competitors, review rival features, UX or architecture, or turn such a review into improvement proposals. Triggers include "similar apps", "competitors", "benchmark", "what can we learn from X", "review products".
---

# Product benchmark

## Overview

Find the closest products, have separate experts study each one, check what they say, and give the user one page of decisions.

**Core principle:** the product under review is studied as hard as its rivals. The most valuable findings are usually things it already stores but doesn't show, or bugs a reviewer trips over while comparing.

**REQUIRED SUB-SKILL:** `orchestrator` for every agent (Rex tab, brief format, closing).

## The team

| Role | How many | Model | Delivers |
|---|---|---|---|
| Scout | 1 | opus | 12+ candidates, a shortlist of 5 with different strengths, a source per fact |
| Product expert | 1 per app | opus | Jobs, evidence of value, gaps, up to 5 proposals |
| UX/UI expert | 1 per app | opus | Side-by-side screens, up to 5 changes with before/after sketches |
| Tech expert | 1 per app | opus | How it is built, shared hard problems, up to 4 proposals |
| You | | | Baseline, checking, the page |

One expert has one app and one viewpoint. Use the viewpoints the user asked for; with none named, use all three.

## Steps

1. **Launch the scout** (brief in [briefs.md](briefs.md)).
2. **Write the baseline while it runs.** `baseline.md`: what exists screen by screen, decisions already made (reviewers may only challenge them under "Worth questioning"), known gaps, what the real data looks like, paths to screenshots. For tech, a one-page `tech.md` too.
   - **Screenshots must show today's version.** Reuse recent ones from the project; otherwise take them yourself from a local run with test data. Before opening a live product, check in the code that viewing a page changes nothing. Look at every image.
   - **Real data** comes from a read-only route: connector, export, backup copy. If there is none, say so on the page.
3. **Check the shortlist.** Swap weak picks, keep the rejects with a reason.
4. **Fetch rival screens once, yourself:** `bash scripts/store-shots.sh <out-dir> <name>:<app-store-id> …`. For anything not on the App Store (web, desktop, TV, self-hosted), save images from its site, help pages or repository into the same folders.
5. **Launch the experts,** at most 8 running at once (count your other busy sessions, they share the plan), starting the next as each one finishes: a bigger wave can use up the plan's usage limit and stall them all. Redirect input on every launch (`rex run … </dev/null`), or a run of launches can hang.
6. **As each report lands:** read it, close its tab, and check its claims (next section). Expect a message from each agent; don't watch files.
7. **Test every proposal against the real data:** does this happen with what they really have? This reorders the list more than any report does.
8. **Build the page** as a private artifact (read the artifact guide first). Publish it once the first reports are checked, marked as in progress, and update the same link as more land. If reports are missing when the user returns, the page names them.

If the user adds apps or a viewpoint midway, run the same process for just those and tell the new experts which reports exist, so they report only what's new.

## Working while the user is away

- Make the reversible choice, note it on the page, and carry on.
- An agent that goes quiet: look at its tab. Paused by a usage limit, it resumes by itself; don't start a duplicate. Stuck on a permission prompt: leave the prompt for the user, close nothing, and do that review yourself or name it as missing.
- An agent that died: relaunch once with the same brief.

## Checking claims

- **About our product:** open the file or screenshot. Only confirmed claims go on the page as facts.
- **About the outside world** that a proposal depends on (a rule, a feed, an API): open the source yourself.
- **About a rival:** needs a URL or a named image. Store pictures are marketing.
- **Agreement is a signal, not a vote.** Count how many of all the reviews raised an idea and show it, but overrule the majority when the real data says so, and say why.

## The page

In this order:
1. The recommendation in the headline, with the single most urgent finding under it.
2. Proposals grouped by **when they are needed**, not by app: against the user's real deadline if there is one (a launch, a trip), otherwise by moment of use (fix now, next time they do X, later). Each has: number, what changes, why it matters to them with their own data, effort, "raised in N of M reviews", and a tick box. Recommended ones start ticked.
3. What not to build, including popular ideas you overruled, with reasons.
4. Past decisions worth reconsidering, with your view.
5. Things noticed in their data that aren't about the product.
6. One table: each app, best at, take, leave.
7. "Your answer": text built from the ticks, with a Copy button.
8. Sources, rejected candidates, and how far to trust it: what was checked, how, and what nobody could confirm.

Bugs found in the product go first in their group and are called bugs.

## Final message

The link, the most urgent finding with a workaround they can use today, how many items and when, and what you noticed in their data. Nothing gets built until they send their answer.

## Common mistakes

| Mistake | Instead |
|---|---|
| One reviewer covers several apps or viewpoints | One app, one viewpoint each |
| Ranking by how impressive the rival's feature is | Rank by what the user will hit first |
| "We lack X", from a report | Grep for it; it is often there but hidden |
| Repeating a proposal in several words | Merge, and count the reviews behind it |
| Stopping when an agent goes quiet | Look at its tab: a usage limit resumes by itself |
| Page only at the end | Publish a first version, then update it |
| Renumbering items in an update | Keep numbers stable and add new ones at the end: the user may already have noted them |
