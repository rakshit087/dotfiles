---
name: make-prove
description: Create or repair the prove skill for one product, so Claude can start the real app and use it like a person would before saying a change is done. Run by hand with /make-prove inside the product's repo.
disable-model-invocation: true
---

# Make a prove skill

The result is `.claude/skills/prove-<product>/SKILL.md` in the product's repo, under 80 lines, that has passed one real run. If one exists, repair it instead of writing a second.

## 1. Find out, from the repo

Read the README, the scripts, the CI file and the existing tests. Work out:

- **Start:** the exact commands, ports, database and test data, and how to know it is ready.
- **Sign in:** which test account, and the name of the setting that holds it. Never write a password or key into the skill.
- **Drive it:** web: the browser tool this machine has (`browser-skill`, Playwright or the built-in browser). iPhone: `fast-ios`, or the simulator. Android: the emulator, with Maestro if the repo has it. A service with no screen: send the requests its real caller sends. A command-line tool: run it. A game: a script with real clicks. A Mac app: open the built app and look at it.
- **Danger:** which addresses are production, and anything that charges money, messages people or deletes data.

## 2. Ask the user once

Offer 3 to 5 journeys, each one line: who does what, and what they should see at the end. Take them from the main screens and from bugs people have really found (fix commits, tickets). Ask which matter most and what is missing. Skip any question the repo answers.

## 3. Start it for real

Follow your own notes from a clean state. Fix each note that was wrong. If the app cannot start here, stop and say exactly what is missing. Do not write a skill from guesses.

## 4. Write the skill

Use these parts, in this order:

1. **Name and when to use it:** after any change to this product, and after a staging deploy.
2. **Start it:** commands that you ran and that worked.
3. **Journeys:** the first always runs, the others when the change can touch them. Each ends in something visible to check.
4. **Try to break it:** empty, wrong file, sent twice, no permission, a slow partner. Only the cases that fit this product.
5. **Staging:** the address and what must exist there. Name production and say never to test on it.
6. **What this does not prove:** what still needs a person or a real device, and which journeys cannot run in a cloud session, such as an iPhone app or anything that needs this machine's network.
7. **Report:** each journey passed, failed or not run, with a picture. Not run means "not verified", never "done".

If a journey can be a script the repo already has a place for, write the script and let the skill call it. A script gives the same answer every time, and CI can run it later.

## 5. Test the skill

1. Give the skill to a fresh agent with no other help. It must start the app and finish the first journey.
2. In a temporary copy, break that journey on purpose. The skill must report a failure. If it still passes, it checks too little.
3. Stop everything you started and remove the test data you made.

## Report

Where the skill is, which journeys ran, whether it caught the planted fault, and what it cannot check. Leave the new files uncommitted for the user to read, unless they asked for a commit.
