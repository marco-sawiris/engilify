# Engilify content import status

Last checked: 2026-12-01  
Target: Flutter app, offline-first, Android 10+

## Integration rule

A repository's MIT license covers the code and files actually included under that license. It does **not** automatically clear third-party Bible translations, liturgical texts, audio recordings, or media embedded in the repository. No source text is copied into the application until its redistribution terms are verified.

## Sources reviewed

| Source | Data observed in upstream repository | Intended use | Current integration status |
|---|---|---|---|
| [pierresaid/katameros-api](https://github.com/pierresaid/katameros-api) | SQLite/API for daily readings, calendar, synaxarium and Bible | Bible and Katameros | Not imported; database and individual data rights need separate verification |
| [abanobmikaeel/coptic.io](https://github.com/abanobmikaeel/coptic.io) | Arabic JSON files for Bible, Agpeya, synaxarium, annual Tasbeha, Vespers incense and St. Basil liturgy | Primary liturgical data candidate | Not imported; upstream source attribution exists, but third-party text redistribution rights are not established by the repository's MIT code license |
| [abanoubha/agpeya](https://github.com/abanoubha/agpeya) | Android Agpeya app and prayer resources | Cross-check Agpeya structure | Not imported; embedded text rights need separate review |
| [amir-magdy-of-wizardlabz/kiahk](https://github.com/amir-magdy-of-wizardlabz/kiahk) | Coptic calendar calculations | Calendar logic | Not imported; review the Dart package/API and MIT notice before adopting |
| [jabrah234/coptic_ai](https://github.com/jabrah234/coptic_ai) | JSON references for Agpeya and synaxarium | Secondary cross-check | Not imported; verify that required LFS objects are available and content rights are clear |
| [randogoth/coptic-synaxarium](https://github.com/randogoth/coptic-synaxarium) | English synaxarium JSON | Secondary synaxarium source | Not imported; "Free to use" is not a sufficiently explicit redistribution license |

## Coptic.io coverage limits

The upstream `docs/COVERAGE.md` and `docs/GAP-REPORT.md` describe the following state (their survey date is 2026-07-31; recheck upstream before each import):

- Agpeya: seven hours and three midnight watches exist in Arabic and English. The report identifies 17 prose gaps, mainly English-side gaps; Coptic Agpeya is absent.
- Synaxarium: daily Arabic and English cycle is described as complete.
- Katameros: daily readings cycle is described as complete.
- Tasbeha: annual seven-day cycle exists; Kiahk and seasonal cycles are missing.
- Raising of Incense: Vespers exists; Matins is missing.
- St. Basil Liturgy: partial skeleton, mainly from the Thanksgiving Prayer onward; major opening and Liturgy-of-the-Word sections are absent.
- St. Gregory and St. Cyril liturgies, Holy Week, sacramental rites and other services are not complete in this source.

## Current Engilify repository state

- The only bundled Bible text file is `assets/vd_text.json`, containing Mark 1 (45 verses) and Psalm 1 (6 verses).
- `assets/bible.json` and `assets/deutero.json` are not bundled; therefore the full Bible and Deuterocanonical books are not integrated.
- The existing Agpeya screen has a prayer list and reader shell, but most entries do not yet have verified, distributable prayer text.
- The content registry includes planned modules for calendar, readings/Katameros, synaxarium, psalmody, Khulagy, Sagda and other services; these are not equivalent to populated content.
- Reader audio tracks and reader portraits referenced in code are not bundled.
- Ambient audio currently bundled: rain, wind, waves and crickets. Other IDs in the former manifest did not have matching files.
- Background images currently bundled: seven generated backgrounds and three credited photo backgrounds. No background videos are bundled.

## Import sequence

1. Confirm text redistribution rights and exact source/version for each corpus.
2. Import Bible and Deuterocanonical corpus; validate book/chapter/verse counts against the Coptic Orthodox canon and the selected Arabic translation.
3. Import Agpeya and synaxarium with source metadata per dataset and per section.
4. Import Katameros readings and calendar data; verify liturgical date calculations.
5. Import Tasbeha, incense and liturgies only to the extent their source coverage is complete; label every known gap.
6. Add the remaining rites only from verified Orthodox sources with explicit redistribution permission.
7. Run Flutter analyze, unit tests, APK build and Android 10 device tests.

## Important

No third-party liturgical text, Bible dataset, or recording is claimed to have been imported by this change. This document distinguishes inspected upstream data from content actually shipped in Engilify.
