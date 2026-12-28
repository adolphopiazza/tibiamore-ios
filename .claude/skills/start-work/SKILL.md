---
name: start-work
description: Starts a new piece of work on Tibia More from an up-to-date develop branch. Use before changing any file for a new feature, fix or chore, when the user says "start", "new feature", "fix this bug" or names a TIBIAMORE ticket, and the current branch isn't already the one for that work.
argument-hint: "[what you want to do] [TIBIAMORE-NN]"
---

# Start work

Create a branch for this work: $ARGUMENTS

1. Run `git status --short` and `git branch --show-current`.
   - If there are uncommitted changes, stop. List them and ask what to do. Don't stash, discard or carry them over.
   - If the current branch already belongs to this work, say so and stay on it.
2. Pick the name:
   - `feature/` for something new, `bugfix/` for a fix, `chore/` for everything else.
   - Then the ticket if the user gave one, then two to five lowercase words with hyphens. Never invent a ticket number.
   - Examples: `feature/TIBIAMORE-63-monk-support`, `bugfix/character-online-status`.
3. Create it from the latest `develop`:

   ```bash
   git fetch origin
   git switch --no-track -c <branch> origin/develop
   ```

   If the fetch fails, stop and say so. If the branch exists, ask before using it or choosing another name.
4. Say which branch you created and from which commit, then start on the task.

Pull requests for this branch go to `develop`, never to `main`.
