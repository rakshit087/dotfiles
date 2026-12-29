---
name: debug
description: Find and fix the cause of a bug, starting from evidence. Use when something fails, behaves differently from what was expected, or the user asks "why did this happen", "check the logs" or "it still doesn't work".
---

# Debug

1. **Get the evidence yourself** before asking the user to refresh, retry or tap again: logs, database, network calls, the running app. If the repo has a skill for tracing a request, use it.
2. **Reproduce it** with one command or test that fails. If you cannot, say so and say what you tried.
3. **Say what you know and what you are guessing**, separately. Do not blame another system (the till, the network, the browser) until its own data shows it.
4. **Find the cause.** Change one thing at a time. Ask what made this possible, not only which line failed.
5. **Fix the cause** with the smallest change, and keep the failing test.
6. **Look for the same mistake nearby** and list what you find. Fix only what is asked.
7. **Check it in the running app** with the product's `prove-…` skill.

After three failed fixes, stop. The design is probably wrong: write what the three attempts showed and use `shape`.

Error messages count as bugs. If the app said "offline" or "could not reach the server" for something else, fix the message too.

Explain it in this order: what the person saw, the cause in one plain sentence, the fix, the proof.
