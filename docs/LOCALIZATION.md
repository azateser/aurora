# Aurora localization

[Türkçe](LOCALIZATION.tr.md)

## Overview

Aurora uses a QML singleton, `I18n`, registered in `shell/Aurora/Services/qmldir`, to translate interface strings. The implementation uses Quickshell's `FileView` to read UTF-8 JSON catalogs without additional runtime dependencies. Six catalogs are supplied: English (`en`), Italian (`it`), French (`fr`), German (`de`), Spanish (`es`) and Turkish (`tr`), with 97 keys each.

## Language selection and fallback

By default, `I18n.language` is `auto`. The service checks `LC_ALL`, `LC_MESSAGES`, `LANG` (in that order, ignoring empty values), and finally `Qt.locale().name`. It extracts the lower-case language code and checks `supportedLanguages`. Unsupported languages select English. For each key, `I18n.tr(key)` returns the selected translation, then the English translation, then the key itself if neither catalog contains a string. Invalid JSON is logged and treated as an empty dictionary. The language is selected from the process environment; restart Aurora after changing the environment or editing catalogs. There is no user-facing language selector.

## Adding or changing translations

1. Catalogs live in `shell/Aurora/Services/translations/`. Use `en.json` as the reference and copy it to a new file named after the language code, e.g. `pt.json`.
2. Translate values, not keys. Keep UTF-8 encoding and valid JSON. Preserve placeholders and formatting where applicable; keep identifiers and command strings unchanged.
3. Add the new code to `supportedLanguages` in `shell/Aurora/Services/I18n.qml`.
4. For new UI text, import `Aurora.Services` in the relevant QML component and use a descriptive, stable key, e.g. `I18n.tr("common.open")`. Add the key to the English catalog and the other catalogs. Never use translated labels as action IDs, category IDs or persisted settings values.
5. Test the new language and English fallback using the procedure below. Check long labels, menu widths, tooltips and dialogs.

The application scanner in `Apps.qml` also looks for localized `Name[...]` entries in the `[Desktop Entry]` section of desktop files, using the locale-specific variants before falling back to `Name`. Application names may therefore follow the system locale even when Aurora's own UI falls back to English.

## Testing the dock with temporary language variables

Run these commands from the Aurora repository root in a terminal. They affect only the launched process and its children, not the desktop's permanent language settings. The existing `scripts/dock.sh` sets `QML_IMPORT_PATH`; use it rather than invoking Quickshell directly to start the dock.

Check available system locales with `locale -a`. If a test locale is unavailable, the custom translation service can still read the environment string, but Qt or other applications may issue warnings or use a different locale. For a full locale test, use an installed locale.

Before **each** test, stop the running dock:

```sh
quickshell kill --path "$PWD/shell/dock-only.qml"
```

Then run **one** of these commands, depending on the language being tested:

```sh
# English
 env LC_ALL=en_US.UTF-8 LC_MESSAGES=en_US.UTF-8 LANG=en_US.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# Italian
 env LC_ALL=it_IT.UTF-8 LC_MESSAGES=it_IT.UTF-8 LANG=it_IT.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# French
 env LC_ALL=fr_FR.UTF-8 LC_MESSAGES=fr_FR.UTF-8 LANG=fr_FR.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# German
 env LC_ALL=de_DE.UTF-8 LC_MESSAGES=de_DE.UTF-8 LANG=de_DE.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# Spanish
 env LC_ALL=es_ES.UTF-8 LC_MESSAGES=es_ES.UTF-8 LANG=es_ES.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# Turkish
 env LC_ALL=tr_TR.UTF-8 LC_MESSAGES=tr_TR.UTF-8 LANG=tr_TR.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# Unsupported language: Aurora UI should fall back to English
 env LC_ALL=pt_PT.UTF-8 LC_MESSAGES=pt_PT.UTF-8 LANG=pt_PT.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
```

For each test, inspect dock context menus, tooltips, settings and the search placeholder. Check that actions still work and that translation keys do not appear in place of text. Inspect `/tmp/aurora-dock.log` for errors. To check a missing individual key, temporarily remove a key from a non-English catalog in a disposable test checkout and restart; the English value should appear. Restore the catalog afterward.

To restore the normal system language, stop the dock again and start it without overrides, from a terminal with the normal session environment:

```sh
quickshell kill --path "$PWD/shell/dock-only.qml"
nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
```

## Validation and limitations

The catalogs have matching key sets. Preliminary dock-mode checks on CachyOS/KDE Plasma with Quickshell 0.3.2 covered Italian, English, French and Turkish; German settings were checked visually and Spanish was checked partially. Unsupported-locale and missing-key behavior should be verified explicitly. Full-shell components, including the launcher, stack panel and top bar, still require runtime testing. Native-speaker review is welcome, especially for Turkish. The separate dock-only Empty Trash signal fix is not part of this localization contribution. Existing disabled settings sections remain disabled. Automatic live reloading of catalogs is not guaranteed; restart for reliable tests.
