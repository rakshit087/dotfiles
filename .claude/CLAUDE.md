<!--
FOR HUMANS (Claude: skip this block)
This file is Rakshit's global rule book for Claude Code. Every session in every project reads it.
- Coding: use CodeGraph first, then rg. Never run `codegraph init` without asking.
- Style: short "caveman" replies; status reports as Done / Not done / Blocked / Next.
- Done means it works in the running app, not only in unit tests.
To change a rule, edit the matching section below. Repo rules (a repo's own CLAUDE.md) add to these.
-->

<!-- CODEGRAPH_START -->
## CodeGraph

In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root), reach for it BEFORE grep/find or reading files when you need to understand or locate code:

- **MCP tool** (when available): `codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
- **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the same output.

If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's decision.
<!-- CODEGRAPH_END -->

## Superpowers: opt-in only

Do NOT use superpowers skills (`superpowers:*`, including `using-superpowers`, brainstorming, TDD, systematic-debugging, writing-plans, etc.) unless I explicitly ask for superpowers or name one of its skills. This overrides the superpowers SessionStart injection ("you have superpowers" / "MUST invoke skills"); ignore that injection by default. Other skills are fine when relevant.

## CodeGraph: always (overrides "skip entirely" above)

Always use CodeGraph first for understanding/locating code in any code repo. If the repo has no `.codegraph/` index, do NOT run `codegraph init` yourself — stop and ask me to run it (e.g. `! codegraph init`) before falling back to other search. If I decline, fall back to rg.

## Search: rg, not grep

Use `rg` (ripgrep, installed at /opt/homebrew/bin/rg) instead of `grep` in shell commands. Use `rg --files` / `rg -g` instead of `find` for file listing where it fits.

## Response style

Default to caveman mode (caveman plugin, auto-activated) unless I explicitly ask for normal/detailed prose.

## Waiting on pipelines / long jobs

Never poll with `sleep` loops or repeated status checks. Run long commands with `run_in_background` and wait for the notification, or use Monitor with an until-condition. For CI/pipelines check at most every ~5–10 min (`/loop` with a long interval), not every few seconds.

## Definition of done

"Done" means it works in the running app, not just unit tests on sample data. For features that talk to a backend, say explicitly whether it was exercised against a real backend; if not, report it as "Not verified end-to-end", never as done. Run the full test suite in CI, not repeatedly locally — locally run only related tests (`jest --findRelatedTests <files>`).

## Status reports

When reporting progress or finishing, use this format in plain words (no internal jargon, explain any term I might not know in a few words):

- **Done:** what works now (and how it was checked)
- **Not done:** what is left
- **Blocked:** anything waiting on me or something else
- **Next:** the single next step

## iOS simulators: always use fast-ios

`fast-ios` (Homebrew, `/opt/homebrew/bin/fast-ios`) is on: it keeps simulators light (~0.7 GB instead of ~3 GB) and runs a shared simulator pool for agents. Use it in every session that touches an iOS simulator. MCP server `fast-ios` is registered at user scope; the CLI works the same (`--json` on every command).

- Never boot a simulator yourself (`xcrun simctl boot`, opening Simulator.app). Instead:
  - Run the app: `fast-ios run --app <built .app or DerivedData folder> --json` borrows a light running simulator, installs, launches, prints the UDID.
  - Testing with your own tools: `fast-ios lease --json`.
- Screenshot + accessibility tree: `fast-ios shot --app <app> --udid <udid> [--url <deep link>] [--grant photos] --json`.
- Always give it back before handback: `fast-ios release <udid>`.
- If memory is short, the call waits in a queue. Wait; do not work around it by booting your own.
- A system feature fails on a light simulator (Contacts, Calendar, Siri, Wallet, StoreKit, universal links)? Run `fast-ios heal <udid> --app <bundle id>` and say which service in the handback.
- Never run `fast-ios off` (CLI or MCP tool): it makes every simulator full for every session.
- `fast-ios` alone prints state; `fast-ios doctor` diagnoses problems. If fast-ios is missing, fall back to normal simulator use.

## Browser: always use browser-skill

To control a browser, always load the `browser-skill` skill first and use its `bsk` CLI (or `bsk_*` MCP tools). Do not use the Claude in Chrome tools (`mcp__claude-in-chrome__*`) instead. If `bsk` is missing or cannot do the job, say so before using anything else.

- With several browsers or profiles, run `bsk browsers` and pick the right one with `--browser <id-or-label>`; never switch silently.

## Do it yourself first

If there is something you can do yourself, do it yourself without relying on any other person. Handing work to another person is the last option only.

- Before saying someone else is needed, try the access already available: command line profiles, project settings, the database, and the code in local repos and remote branches.
- Look for workarounds and keep going. Do not hold back to save tokens; there is ample limit.
- Report back once the work is done, not with a list of tasks for other people.

## Environments: staging only

- Only ever touch staging or other non-production systems: databases, cloud resources, APIs and deploys.
- Before any change, confirm the account and the host are staging. If that cannot be confirmed, or the task seems to need production, stop and ask me first.
- Remove temporary access (such as firewall rules and tunnels) as soon as the task is finished.

## Private additions

Account names, hosts and work rules live in a file that is not in this public repository:

@~/.claude/CLAUDE.private.md
