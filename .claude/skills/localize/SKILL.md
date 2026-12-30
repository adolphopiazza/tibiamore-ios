---
name: localize
description: Adds or fixes text in Tibia More's string catalog in every supported language, and finds missing translations. Use when adding or changing any user-facing text, when asked to translate something, to check translations, or to add a new language.
argument-hint: "[text or screen] | check | add [language]"
---

# Localize

Request: $ARGUMENTS

Text lives in `Tibia More/Common/Localizable.xcstrings`. The supported languages are `knownRegions` in the Xcode project: English (source) and `pt-BR` today. German, Polish, Spanish and Italian are planned.

## Check

```bash
python3 .claude/skills/localize/scripts/check_strings.py
```

It reports keys with missing translations, keys used in code but absent from the catalog, and text that probably needs a key. It exits with 1 if it finds any of the first two. There were gaps before this skill existed, so compare with the result before your change, and report old gaps instead of fixing them unasked. For a planned language, add `--language de`.

The third list needs judgement. Names such as Rashid, GitHub and TibiaWiki belong there and stay as they are.

## Add or change text

1. Search the catalog first. A key with the same meaning may exist.
2. Name the key like its neighbours, `Area.Thing`, such as `Character.Search.Find`. Simple one-word labels use the English word itself, such as `Level`.
3. Add it in **every** supported language, with `"extractionState" : "manual"`:

   ```json
   "Guild.War" : {
     "extractionState" : "manual",
     "localizations" : {
       "en" : {
         "stringUnit" : {
           "state" : "translated",
           "value" : "In War"
         }
       },
       "pt-BR" : {
         "stringUnit" : {
           "state" : "translated",
           "value" : "Em guerra"
         }
       }
     }
   },
   ```

   Edit only the entries you need, in alphabetical order, and keep Xcode's format (two spaces, and a space before each colon). Don't rewrite the file with a script, because that changes every line.
4. Use it in code. SwiftUI translates literals, as in `Text("Guild.War")`. A `String` variable needs `.localized`, as in `Text(viewModel.viewTitle.localized)`.
5. For counts, use plural variations in the catalog, not `if count == 1`.
6. Run the check again, then look at the screen in each language: `run_simulator.sh --language pt-BR`.

## Translating

- Write what a Tibia player in that language would say, briefly, matching the tone and terms already in the catalog.
- Tibia names stay as they are in the game: Rashid, characters, creatures, bosses, spells, items, cities and worlds.
- Keep placeholders such as `%@` and `%lld`. Number them (`%1$@`) if their order changes.
- If you aren't sure about a translation, say which one, so that the user can check it.

## Add a language

Only when the user asks. Add its code to `knownRegions`, then translate every key. Add a case to `AppLanguage.Languages` too, which puts it in the app's language switch. Before you start, ask the user which wiki it should use, because there are only an English and a Portuguese one.
