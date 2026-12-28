# Tibia More: rules for AI agents

Tibia More is a SwiftUI companion app for the game Tibia, live on the App Store. It was written by hand, and it should keep reading that way: match the code around you, keep changes small, and don't refactor code the task doesn't need.

## Product

- The app is free forever. No ads, subscriptions, in-app purchases, tracking, analytics or paid SDKs.
- There are no third-party dependencies. Ask before adding one.
- Tibia and its artwork belong to CipSoft. Don't add new CipSoft assets without asking.
- `PrivacyInfo.xcprivacy` declares what the app accesses. Update it if you use another API that Apple requires a reason for.

## Git and releases

- `main` is exactly the app that is approved and live on the App Store.
- `develop` is the next release. App Store builds are always made from it.
- `feature/version-2` holds the 2.0 redesign until it is finished. See "Version 2.0" below.
- Never commit to `main`, `develop` or `feature/version-2` directly, never force push, and never merge a pull request. The owner merges.

The order never changes:

1. Branch from `origin/develop` (`/start-work`).
2. Open a pull request to `develop`.
3. Upload the build from `develop` (`/upload-build`, started only by the owner).
4. Wait until Apple approves it.
5. Only then open the pull request from `develop` to `main` (`/release`).

Branches are `feature/`, `bugfix/` or `chore/` plus a short name, with the ticket if there is one: `feature/TIBIAMORE-63-monk-support`. Commit messages start with `feat:`, `bugfix:` or `chore:`.

### Version 2.0

2.0 is built apart, so `develop` can keep shipping fixes. It replaces steps 1 and 2 above:

- Branch from `origin/feature/version-2`, start the short name with `v2-` (`feature/v2-calculators`, or `feature/TIBIAMORE-70-v2-calculators` with a ticket), and open the pull request to `feature/version-2`.
- `feature/version-2` goes into `develop` once, when all of 2.0 is ready. The other steps then follow as usual.
- To bring a fix over from `develop`, branch from `origin/feature/version-2`, merge `origin/develop` into that branch and open a pull request to `feature/version-2`. Don't open one from `develop` itself, because resolving its conflicts on GitHub would commit 2.0 code to `develop`. The owner merges these with a merge commit, not a squash.
- `project.pbxproj` conflicts if `develop` added files. Keep the 2.0 version, which finds the files by itself, and carry over only changed build settings, such as the version.

## Secrets

This repository is public. Never read, print, copy or commit signing keys, certificates, provisioning profiles, `.env` files or anything in `~/.appstoreconnect`. Never ask for their contents in chat. If you find one in the repository, stop and tell the owner without showing it.

## Commands

Run these from the repository root. `build/` is ignored by git.

Build for the simulator. Add `-configuration Release` to check the production configuration too:

```bash
xcodebuild build -project "Tibia More.xcodeproj" -scheme "Tibia More" -destination "generic/platform=iOS Simulator" -derivedDataPath build/DerivedData -quiet
```

Run the unit tests:

```bash
xcodebuild test -project "Tibia More.xcodeproj" -scheme "Tibia More" -destination "platform=iOS Simulator,name=iPhone 17,OS=latest" -derivedDataPath build/DerivedData -only-testing:"Tibia MoreTests" -quiet
```

They cover the calculator formulas well and little else, so passing them says nothing about the screens. The command avoids the iPhone 18 Pro, which the owner tests on. Don't run `Tibia MoreUITests` routinely: they launch the app many times, and each launch spends API requests.

Build, install and open the app (`/run-simulator`). `--help` lists the options:

```bash
.claude/skills/run-simulator/scripts/run_simulator.sh
```

Check translations (`/localize`):

```bash
python3 .claude/skills/localize/scripts/check_strings.py
```

## TibiaData API

- Data comes from [TibiaData](https://tibiadata.com) **v5**. We don't own that backend and can't change it.
- Debug builds use `dev.tibiadata.com` and Release builds use `api.tibiadata.com`. Always go through `String.tibiaDataURL` and `String.Endpoints` in `URLConstants.swift`. Never write a TibiaData URL anywhere else.
- **The dev server allows 1 request per second and 100 per hour**, shared by everything on the same connection, including other agent sessions. Launching the app already spends several. Work with previews and saved JSON, and don't call the API in loops or tests.
- Production doesn't allow filtering highscores by vocation. That is why the picker in `HighscoresView` is commented out.
- A missing character returns a 404 whose JSON has only `information`. `CharactersService` turns the missing `character` into `APIErrors.errorOnAPI`.
- `NetworkService` throws only for 429 and 5xx responses and decoding errors, so models need optional fields wherever the API can leave something out.
- Wiki search uses TibiaWiki (Portuguese) or Tibia Fandom (English), chosen by `AppLanguage`.
- `NetworkService` makes debug builds wait for their turn on the dev server, so a screen with many requests fills in slowly there. Release builds don't wait.
- News, worlds, characters and boosted monsters go through `ResponseCache`. Pass `isRefreshing: true` when the player pulls to refresh.
- `NewsParser` turns the HTML of the news into SwiftUI content. Don't add a web view for it.
- Use `ServerSave` for anything that depends on the day in the game.
- Rashid's city is calculated on the device. Rashid's items and the spells come from the JSON files in `Networking/JSON`.

## Architecture

```
Tibia More/
  Common/       Tab bar, navigation routes, storage, string catalog
    Design/     2.0 look: fonts, text styles, vocations and shared components
  Features/     Today, News, Characters, Calculators, Worlds, Utils, Wiki
  Helpers/      Extensions and shared styles
  Networking/   One folder per area: a service and its Models/
```

The flow is `View` → `…ViewModel` → `…Service.shared` → `NetworkService<T>`.

- **Views** are structs that own their view model with `@State`. Longer bodies are split into private computed properties. Rows get their own file.
- **View models** are `@Observable final class …ViewModel`. No `ObservableObject` or Combine. Most have `isLoading`, `hasError` and the loaded data, and reset `isLoading` in a `defer`.
- **Every method that changes UI state is `@MainActor`.** Without it, a screen can stay stuck on loading or crash.
- **Load data from `.task`, not from a view model's `init`.** SwiftUI can create a view model more than once, and each `init` that fetches repeats the request. `.task` runs again when the user comes back to a screen, so skip the request if the data is already loaded.
- **Services** are `final class …Service` with `static let shared`. They unwrap the response, and log and rethrow errors. View models never use `URLSession` or `NetworkService` directly.
- **Models** are structs named `…Model`. Snake case is converted by the decoder, so `CodingKeys` are rarely needed.
- Use `async`/`await`. Avoid new force unwraps, above all on API data.
- Saved characters are names in `UserDefaults`, always through `DefaultStorage`. Never change its keys without migrating what users have saved.

The project uses synchronized folders: files inside `Tibia More`, `Tibia MoreTests` and `Tibia MoreUITests` belong to that target without editing `project.pbxproj`. So don't leave notes or scratch files there, because they end up in the app. `Tibia-More-Info.plist` has only the keys Xcode can't generate, such as the list of fonts.

## Navigation

- Each tab owns a `NavigationPath` in `TabBarView` and passes it down as a `Binding`. Tapping the selected tab empties its path.
- Every destination is a case in `NavigationRoutes`, inside the enum of its tab, and is handled by a `navigationDestination(for:)` that the root view of that tab adds. Groups that more than one tab can use are modifiers in `NavigationDestinations.swift`, such as `worldsDestinations`.
- Navigate by appending a route to the path. Don't add a nested `NavigationStack` or `NavigationLink(destination:)`.

## UI

- SwiftUI only. The existing UIKit uses are `SafariView`, the alert tint in `TodayView`, copying text in `PartyPaymentsView`, and opening Settings and reading the version in `AboutView`. Don't add others without asking.
- **iOS 17 is the minimum.** Wrap newer APIs in `#available` with a real fallback, as `BrowserWebView` (iOS 26) and `BrowserView` do.
- The app runs on iPhone in portrait and on iPad in every orientation.
- Every screen must work in light and dark mode. New views get a preview for each, as in `TodayView`.
- Two looks exist until 2.0 is finished. A screen uses one or the other, never both:
  - **Screens not redesigned yet:** `Color.accentColor`, system colours and `.fontDesign(.serif)`.
  - **Redesigned and new screens:** the `theme…` colours, `.appFont(…)`, `ThemePrimaryButtonStyle` and the components in `Common/Design/Components`, inside a `ThemeScreen` (only `TodayView` has its own, for the castle). Bottom sheets use `ThemeSheet`, and questions before deleting something use `.themeAlert(…)` instead of the system's `.alert`. Use a component before writing a new one.
- `.appFont` handles Dynamic Type, Bold Text and number style. Don't use `Font.custom`. Grenze, the title font, is for titles, names and big numbers only.
- `themeRed`, `themeBlue`, `themeGreen` and `themeBrown` are backgrounds for `themeCream` text, and are the same in light and dark mode. `themeGold` and `themeTrim` aren't for text on light backgrounds. `themeAccent` and `themeGoldText` are.
- SF Symbol names go in `String.SFImages`. Other images use the generated asset symbols, such as `Image(.rashid)`.
- Loading shows a `ProgressView` overlay. Errors and empty results show `ContentUnavailableView`.

## Accessibility

This applies to everything you add or change. Older screens don't always comply, so don't use them as the example.

- Use `Button`, or `NavigationLink(value:)` with a route, for anything tappable. Not `onTapGesture`.
- Give icon-only controls a text label, and hide decorative images from VoiceOver.
- Use text styles such as `.title2`, not fixed sizes, and check the layout with large Dynamic Type.
- Never show a status by colour alone. Add text, a shape or a label.

## Languages

- Supported now: English (source) and Brazilian Portuguese. Planned: German, Polish, Spanish and Italian. Leave room for longer text.
- No hardcoded user-facing text. Every string goes in `Common/Localizable.xcstrings` in every supported language (`/localize`).
- Plain `String` values are only translated when they are shown with `.localized`.
- Players can change the language inside the app (`AppLanguage`). SwiftUI texts follow by themselves. Dates and numbers need `.locale(.app)` or `.grouped`, and `String(localized:)` needs `bundle: .app`.
- Tibia names stay as they are in the game: Rashid, characters, creatures, bosses, spells, items, cities and worlds.

## Before you say it's done

- [ ] Debug and Release both build, with no new warnings.
- [ ] You opened the changed screens in the simulator, in light and dark mode. For newer APIs, also on an iOS version that uses the fallback.
- [ ] `check_strings.py` reports nothing new.
- [ ] New UI follows the accessibility rules.
- [ ] The diff has only what the task needs, and no secrets.
- [ ] You said plainly what you didn't test.
