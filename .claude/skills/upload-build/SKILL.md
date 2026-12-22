---
name: upload-build
description: Archives Tibia More from develop, validates it with Apple and, after the user confirms, uploads it to App Store Connect.
disable-model-invocation: true
---

# Upload a build to App Store Connect

Only the user starts this. Run each step from the repository root, in this order, and stop at the first failure. Archiving and uploading can take several minutes.

```bash
.claude/skills/upload-build/scripts/upload_build.sh check
```

1. **Check.** It accepts only `develop`, with no uncommitted changes and identical to `origin/develop`. Show the version, build and commit. If it refuses, explain why and stop. Don't switch branches, stash, commit or push to get past it.
2. **Archive:** `upload_build.sh archive`. This is a Release build, so it uses the production API.
3. **Validate:** `upload_build.sh validate`. Apple checks the archive, but no build is created.
4. **Confirm.** Show the version, build and commit again and ask the user whether to upload. Wait for a clear yes to this question. Starting the skill, or an earlier yes, doesn't count.
5. **Upload:** `upload_build.sh upload --confirm "VERSION COMMIT"`, with the exact values that `validate` printed.
6. **Stop.** Say which version and commit were uploaded. The user chooses the build and presses Submit for Review in App Store Connect. `main` stays untouched until Apple approves it, and then `/release` finishes the job.

If a step fails, show the error lines the script printed. If validation says that the version already exists or is too low, the version needs a bump first (`/release`).

## Signing

- The script uses the Apple account signed in to Xcode, which signs with Apple's cloud-managed distribution certificate. There is no API key or settings file.
- Don't add an API key. Apple refuses cloud signing to keys without that permission, and this repository is public.
- If it fails with "No Accounts", "No signing certificate" or "Cloud signing permission error", ask the user to open Xcode > Settings > Accounts and check that the account for the project's team is signed in. They sign in themselves.
