---
name: run-simulator
description: Builds the Tibia More code that is checked out and opens it in the iOS Simulator. Use when the user wants to run, open, try or test the app or a change, and to check your own work on screen after changing the app.
argument-hint: "[device, iOS version, dark mode, language or Release]"
---

# Run in the simulator

Request: $ARGUMENTS

1. Turn the request into options, and run from the repository root:

   ```bash
   .claude/skills/run-simulator/scripts/run_simulator.sh
   ```

   | The user says | Option |
   |---|---|
   | nothing special | none: iPhone 18 Pro, newest iOS, Debug |
   | another device or iOS version | `--device "iPhone 17"`, `--os 18.5` |
   | dark or light mode | `--dark`, `--light` (stays set on that simulator) |
   | "in Portuguese" | `--language pt-BR` (only for this launch) |
   | Release or the production API | `--release` |
   | which simulators there are | `--list` |

   It includes uncommitted changes, and installs over the existing app, so saved characters stay. A first build can take a few minutes.

2. Act on the result:
   - **It runs:** say the branch, version, configuration and simulator it printed.
   - **The build failed (exit 1):** show the errors it printed, with file and line. Fix them only if they come from your own change or the user asks.
   - **No such simulator (exit 3):** show the relevant ones from its list and ask which to use. Don't pick one yourself or create one.

3. If this is for the user to test, tell them what to try. Look at `git diff origin/develop...HEAD` (`origin/feature/version-2...HEAD` on a 2.0 branch) and `git diff`, and list the few screens and actions those changes affect, including error cases. If nothing in the app changed, say so.

4. If this is to check your own work, look at the screen (`xcrun simctl io <UDID> screenshot <file>`, or simulator tools if you have them) and say what you saw. A successful launch alone proves nothing.

## Limits

- Debug uses the TibiaData dev server, which allows 100 requests an hour, and every launch spends several. Don't relaunch without a reason.
- Never erase a simulator or uninstall the app. That deletes the characters the user saved.
- The app needs iOS 17. Use iOS 18 to see the fallbacks for features that need iOS 26.
- Another session may be using the simulator. If it is running a build the user is testing, choose another device for your own checks.
