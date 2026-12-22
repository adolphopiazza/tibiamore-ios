---
name: release
description: Prepares a Tibia More release, or finishes one that Apple has approved. Use when the user wants to bump the version, write release notes, prepare the next App Store version, or says that Apple approved a version. It opens pull requests only, and never merges, uploads or submits.
argument-hint: "[version] | approved [version]"
---

# Release

Request: $ARGUMENTS

A release has two stages with the upload and Apple's review between them. Work out which one the user means. If it isn't clear, ask.

| Stage | When | Result |
|---|---|---|
| Prepare | The user wants a new version | Pull request to `develop` with the version, plus release notes |
| Finish | **The user said Apple approved the version** | Pull request from `develop` to `main` |

Never merge a pull request, push to `develop` or `main`, or submit to Apple.

## Prepare

1. `git fetch origin`, then compare what is new: `git log --no-merges origin/main..origin/develop`. If nothing is, say so and stop.
2. Find the current version in `origin/develop`. The app target's `MARKETING_VERSION` appears twice in `Tibia More.xcodeproj/project.pbxproj`, for Debug and Release. The test targets have their own `1.0`, which stays.
3. Use the version the user gave. Otherwise suggest one and ask: patch for fixes, minor for new features. It must be higher than the one on `origin/main`. If `develop` already has a higher version, the bump is done, so skip to step 6.
4. Follow the `start-work` skill to create `chore/version-X.Y.Z`.
5. Change only the app target's two `MARKETING_VERSION` lines. Leave `CURRENT_PROJECT_VERSION`, since Xcode picks the build number at upload. Check that `git diff --stat` shows one file and two changed lines, and that the app builds with the command in `AGENTS.md`.
6. Write the release notes for each language the app supports (now `en` and `pt-BR`):
   - What players will notice, in plain words. No internal changes, ticket numbers or commit messages.
   - Short: one line for each change, most important first. Write the Portuguese as a Brazilian player would say it, not as a literal translation.
   - Only what is really in the commits.
7. Commit as `chore: bump version to X.Y.Z`, push the branch, and open a pull request to `develop` with the release notes in the description. Show the notes in the chat too, so the user can copy them into App Store Connect.
8. Say what comes next: the user merges it, runs `/upload-build` from `develop`, and submits the build for review.

## Finish

Start only after the user has said, in this conversation, that Apple approved this version. A successful upload or "it's in review" is not approval.

1. `git fetch origin`. Check that the version in `origin/develop` is the approved one.
2. `main` must become exactly the approved app, so check that `develop` hasn't moved since the upload. The uploaded commit is in `build/upload/history.txt` if the upload ran in this checkout. Otherwise ask the user which commit it was.
   - If `origin/develop` has later commits, stop. List them and ask how to continue, because the pull request would put unapproved code in `main`.
3. Open the pull request:

   ```bash
   gh pr create --base main --head develop --title "Release X.Y.Z" --body "<release notes>"
   ```

   If one is already open, give its link instead.
4. Give the user the link and stop. They merge it.
