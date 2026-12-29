---
name: shape
description: Turn an idea into a one-page brief before any code. Use when the user describes a new feature, flow, screen, service or game mechanic, says "I want", "let's build" or "what if", or asks for a plan or a design. Not for a bug fix or a small change with one obvious answer.
---

# Shape an idea

The result is one page and one choice, not a plan of tasks. Write no product code here.

1. **Problem first.** Ask who hits this, what they do today, and what the user's own first idea is. Take their idea down before offering yours. If the request already says it, do not ask again.
2. **Find the facts yourself.** Read the code for what already does this job and which system owns the data. Say "read from code" or "read from docs"; docs here have been wrong.
3. **Ask in rounds.** Number the questions that can be answered now, each with a recommended answer, so "yes" is enough. Plain words and one worked example with real numbers or names. No task codes or merge request numbers. Two rounds is the usual limit.
4. **Make it touchable.** If it is a screen or a mechanic, build 3 different throwaway versions that run from one command or one HTML file, using the product's own design system. Open it on the user's screen, not only as a path. For a game mechanic, the user plays it before anything else is built on it. For a service, draw the path of one request with example data instead.
5. **Argue against the favourite.** In at most five lines: why this could be the wrong thing to build, what is simpler, and what happens if we do nothing.
6. **Write the brief** (below) and wait for a yes. Delete the versions that lost.

## The brief: one page

- **Problem:** who, and what goes wrong today.
- **We will:** one or two sentences.
- **We will not:** what is left out on purpose.
- **Where it lives:** which service owns the data, and why not the others. A new table, queue, service or library needs a sentence saying why the existing ones cannot do it.
- **Riskiest part**, and how we find out early.
- **Rough numbers:** how often, how many, how fast it must feel.
- **Undo:** how to switch it off or reverse it.
- **Done means:** 3 to 7 checks a person could do in the running app. These become the tests.
- **First slice:** the smallest piece that is useful alone.

If another person must agree (a reviewer, a client, another team), name them here and get that answer before building.
