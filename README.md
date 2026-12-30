<p align="center">
  <img src="screenshots/app-icon.png" width="128" alt="Tibia More app icon">
</p>

<h1 align="center">Tibia More</h1>

<p align="center">
  A free companion app for <a href="https://www.tibia.com">Tibia</a> players, on iPhone and iPad.
</p>

<p align="center">
  <a href="https://apps.apple.com/app/tibia-more/id6476467812"><b>Download on the App Store</b></a>
</p>

<p align="center">
  <img src="screenshots/today.png" width="24%" alt="Today screen, with the server save countdown, Rashid's city, and the boosted boss and creature">
  <img src="screenshots/calculators.png" width="24%" alt="Calculators tab, with exercise weapons, Tibia Coins, party hunt, EXP tools and offline training">
  <img src="screenshots/party-hunt.png" width="24%" alt="Party hunt calculator, showing what each player gets and who pays whom">
  <img src="screenshots/character.png" width="24%" alt="Character details, with level, vocation, world and guild">
</p>

## About the project

Tibia is an online role-playing game that turns 30 in 2027. Its players check several websites every day: where Rashid is, which boss is boosted, who is online, how to split the loot. Tibia More puts all of that in one native app.

- **Who it's for:** Tibia players who want quick answers on their phone, before or during a hunt.
- **What it costs:** nothing. It's free, with no ads, subscriptions, in-app purchases or tracking, and it will stay that way.
- **Languages:** English and Brazilian Portuguese, which you can switch inside the app. German, Polish, Spanish and Italian are planned.
- **History:** I wrote it as my first solo SwiftUI app and released it in March 2024. Version 2.0, from December 2026, brought a new medieval look, the Today screen and the calculators.

## What it does

| Tab | What you'll find |
|---|---|
| **Today** | Server save countdown, Rashid's week, boosted boss and creature, news, your characters and players online |
| **Characters** | Search for any character, save your favourites and see their details |
| **Calculators** | Exercise weapons, offline training, EXP tools, Tibia Coins and party hunt loot split |
| **Utils** | Worlds, highscores, guilds, kill statistics, creatures, boostable bosses, spells, Rashid's items and fansites |
| **Wiki** | Search the wiki, reopen recent pages and browse by topic |

<p align="center">
  <img src="screenshots/news.png" width="24%" alt="A news article, read inside the app">
  <img src="screenshots/utils.png" width="24%" alt="Utils tab, with a highscores podium and tiles for worlds, creatures, spells and more">
  <img src="screenshots/wiki.png" width="24%" alt="Wiki tab, with topics shown as books on shelves">
  <img src="screenshots/today-dark.png" width="24%" alt="Today screen in dark mode, with the castle at night">
</p>

## Under the hood

- **SwiftUI**, for iOS and iPadOS 17 or later, with a few features that use newer APIs when they're available
- **MVVM** with `@Observable` view models and `async`/`await`
- **No third-party dependencies**
- Light and dark mode, Dynamic Type, and layouts for iPhone and iPad
- Unit tests for the calculator formulas and other logic

Each screen follows the same path:

```
View → ViewModel → Service → NetworkService → API
```

```
Tibia More/
  Common/       Tab bar, navigation routes, storage and translations
    Design/     Fonts, text styles and shared components
  Features/     One folder per area: Today, Characters, Calculators, Wiki...
  Helpers/      Extensions and shared styles
  Networking/   Services, models and local JSON files
```

### Where the data comes from

- **[TibiaData](https://tibiadata.com) v5**, a free community API: news, characters, worlds, guilds, highscores, creatures and more.
- **[TibiaWiki](https://www.tibiawiki.com.br)** (Portuguese) and **[Tibia Fandom](https://tibia.fandom.com)** (English): wiki search and pages.
- **On the device:** the calculators, Rashid's route, spells and saved characters. There's no account, and the app has no server of its own.

## Running it

You need a Mac with Xcode 26 or later.

1. Clone the repository and open `Tibia More.xcodeproj`.
2. Choose the `Tibia More` scheme and an iPhone or iPad simulator.
3. Press **Run**.

There are no packages to install and no API keys to set up. Debug builds use TibiaData's development server, which allows 1 request per second and 100 per hour, so screens fill in more slowly than in the App Store version.

## Contributing

Bug reports, ideas and pull requests are welcome.

- `main` is the version that's live on the App Store, and `develop` is the next one.
- Branch from `develop`, as `feature/`, `bugfix/` or `chore/` plus a short name, and open your pull request to `develop`.
- [AGENTS.md](AGENTS.md) has the project's conventions, build commands and checklist. It's written for AI coding agents, which help with development since late 2026, but it's just as useful for people.

## Credits

Tibia More is an unofficial app made by a fan and isn't affiliated with CipSoft. Tibia is made by CipSoft, and Tibia and its content are copyrighted by [CipSoft GmbH](https://www.cipsoft.com).

The [Grenze](https://fonts.google.com/specimen/Grenze) and [Alegreya Sans](https://fonts.google.com/specimen/Alegreya+Sans) fonts are used under the SIL Open Font License.
