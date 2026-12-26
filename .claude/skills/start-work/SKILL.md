---
name: start-work
description: Starts a new piece of work on Tibia More from an up-to-date develop branch, or from feature/version-2 for the 2.0 redesign. Use before changing any file for a new feature, fix or chore, when the user says "start", "new feature", "fix this bug" or names a TIBIAMORE ticket, and the current branch isn't already the one for that work.
argument-hint: "[what you want to do] [TIBIAMORE-NN]"
---

# Start work

Create a branch for this work: $ARGUMENTS

1. Run `git status --short` and `git branch --show-current`.
   - If there are uncommitted changes, stop. List them and ask what to do. Don't stash, discard or carry them over.
   - If the current branch already belongs to this work, say so and stay on it.
2. Pick the base:
   - `develop` for fixes and changes to the app that is live now.
   - `feature/version-2` for the 2.0 redesign, which includes the new look, the Today and Calculators tabs, and Worlds inside Utils.
   - If it could be either, ask.
3. Pick the name:
   - `feature/` for something new, `bugfix/` for a fix, `chore/` for everything else.
   - Then the ticket if the user gave one, then two to five lowercase words with hyphens. Never invent a ticket number.
   - For 2.0, start the words with `v2-`, such as `feature/v2-calculators` or `feature/TIBIAMORE-70-v2-calculators`. `feature/version-2/...` can't exist, because a branch already has the name `feature/version-2`.
   - Examples: `feature/TIBIAMORE-63-monk-support`, `bugfix/character-online-status`.
4. Create it from the latest base:

   ```bash
   git fetch origin
   git switch --no-track -c <branch> origin/<base>
   ```

   If the fetch fails, stop and say so. If the branch exists, ask before using it or choosing another name.
5. Say which branch you created and from which commit, then start on the task.

Pull requests for this branch go to its base, never to `main`.
