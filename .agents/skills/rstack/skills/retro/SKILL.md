---
name: retro
description: Turn repeated mistakes and repeated requests into automatic checks, and remove rules and code that no longer earn their place. Run by hand with /retro, about once a week.
disable-model-invocation: true
---

# Retro

1. **Read** the week's chats and merged work for the project the user names (default: the current one). Look only for things that happened twice or more: a correction, a bug found by hand, a repeated request, a long wait, something built and then dropped.
2. **Pick at most three.** For each, give the evidence with dates.
3. **Choose the strongest fix that is cheap,** in this order:
   1. delete the thing that causes it;
   2. a check that runs by itself: a type, a linter or boundary rule, a test, a CI job, a hook;
   3. a script or a line in an existing skill;
   4. a line in CLAUDE.md, only if nothing above can do it.
4. **Remove something too.** Name a rule, skill, test, page or file that no longer helps. Skills not used for a month are candidates.
5. **Tidy one place.** Find the module that changed most and was fixed most, and propose one small change that makes it simpler. Propose only.
6. **Show the list and wait for a yes** before changing anything. Never copy secrets or personal data out of a chat.

## Numbers to show each time

- bugs found after we said "done"
- merge requests with a fix or revert in the title, as a share
- time from first message to live on staging
- work built and then dropped
