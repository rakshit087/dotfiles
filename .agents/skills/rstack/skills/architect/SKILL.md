---
name: architect
description: Scan a codebase for the places where its structure causes bugs and slow changes, and show the best fixes as before and after pictures to choose from. Run by hand with /architect, on a whole repo or one named area.
disable-model-invocation: true
---

# Architecture review

The result is one page of pictures and a choice. Change no code until the user picks.

The aim is **deep modules**: a lot of behaviour behind a small, clear entry point. Callers learn little, a change happens in one place, and tests go through that same entry point.

## 1. Choose where to look

- Use the latest main branch from the server, in a temporary copy. The local copy may be behind.
- Look where the user points. Otherwise take the areas that changed most and were fixed most in the last two months (`git log`). Code nobody touches can stay ugly.
- Read the repo's rules, recorded decisions and word list (`GLOSSARY.md` or similar) first. Use its words for things. Do not reopen a decision unless it is causing real trouble, and then say so.

## 2. Look for trouble

Follow two or three real requests from start to end, using CodeGraph if the repo has an index. Note where:

- understanding one thing means opening many small files;
- the same rule is written in two places, or two places disagree;
- one module reaches into another's tables or internals;
- business rules sit in a controller, a screen or a script;
- a file is past 300 lines because it does several jobs;
- the tests need many mocks, or miss the way the parts are joined;
- small functions were pulled out only to be tested, while the bugs are in how they are called.

**The delete test:** imagine the module gone. If its complexity would spread to every caller, it earns its place. If nothing much changes, remove it.

## 3. Prove it before writing it down

Open every line you will cite. When two pieces of code look like the same rule, check that they answer the same question before you suggest joining them. List real bugs you find on the way separately, each with how to trigger it.

## 4. Show the page

Write one HTML file outside the repo. Look at it yourself, then open it on the user's screen and give its full path. At most five candidates, best first. For each:

- a title in plain words, and what gets better for the people who use the product, or for the next change;
- **before and after pictures**, side by side and readable without zooming;
- the files involved, and roughly how many lines go away;
- the risk, and what already protects it;
- a label: do it, worth a look, or only a guess.

Start the page with the one you would do first and why. Put bugs in their own box above the candidates. Write for someone who does not know the code names.

## 5. After the user picks: agree the shape

1. **Talk it through** before any code: what must stay true, what the new module hides, what it depends on, and which tests stay. Ask only what the code cannot answer, each question with a recommended answer.
2. **Design it more than once** when the entry point is not obvious or many callers use it. Give three fresh subagents the same facts and a different aim each: the fewest entry points; the easiest for the most common caller; the most room to grow. Show a short usage example of each, compare them, and recommend one or a mix.
3. **Choose how it will be tested** from what it depends on:
   - only its own logic: test it directly;
   - something with a local stand-in, such as a database: run the stand-in in the tests;
   - our own service over the network: put a small adapter in between, with an in-memory one for tests;
   - someone else's service: pass it in, and fake it in tests.

   Add an adapter only when two real versions exist, and the test one counts. With one, it is only an extra layer.
4. **Keep the words straight.** When a new name is agreed or a vague one is made clear, update the word list if the repo has one. If it has none, offer to start one.

## 6. Make the change

1. Fix the bugs first, each with a test that fails before the fix.
2. **Pin today's behaviour** before moving code: record real inputs and outputs, and compare old with new afterwards.
3. Move in small steps with `build`, one candidate per merge request. Work in parallel only where no two touch the same files.
4. Test through the new entry point, then delete the old tests of the inner pieces it replaced. Do not keep both.
5. A fresh agent runs `review` on each, then the product's `prove-…` skill.
6. Delete the old path in the same piece of work. Two ways of doing one job is worse than either.
7. Record a rejected idea and its reason in one line where the repo keeps decisions, so it is not suggested again.

If a review shows a candidate was wrong, say so and undo that part.
