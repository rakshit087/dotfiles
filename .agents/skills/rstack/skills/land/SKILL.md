---
name: land
description: Take named, reviewed work from branch to live on staging, prove it there, and clean up. Use when the user says merge, land, deploy, make it live or push it, or asks what is merged, pending or live. Staging only.
---

# Land on staging

If the repo has its own skill for merging or deploying, use it for steps 1 to 4. It knows that repo.

"Merge" or "land" on a named merge request is the go-ahead for that one. For "merge all", show the list and order first and wait for a yes.

1. **State.** List the open merge requests: what each does in plain words, checks, conflicts, open comments, who must approve. This list also answers "what is pending?".
2. **Stop and ask** if a reviewer's question is unanswered, or it touches production, secrets or sign-in, or it deletes or renames data.
3. **Merge one at a time,** the oldest dependency first. After each merge, update the next branch and let its checks run. Never force-push.
4. **Wait without polling.** One background command that ends when the checks end. No short sleeps.
5. **Prove it on staging** with the product's `prove-…` skill, on the version that is actually deployed. "The pipeline passed" is not proof.
6. **Clean up.** Remove the worktree, the branch, and any session, tab or pane you opened for this work. Only what you opened.
7. **Tell people.** Update the one status page if there is one, and draft the message for whoever is waiting. The user sends it unless they asked you to.

## Never

- Never change production. If the work needs it, stop and ask.
- Never let work pile up: more than 5 merged changes waiting for a release is something to raise, with the list.

## Report

Live and checked, live but not checked, not live. One line each, plain words first, link after.
