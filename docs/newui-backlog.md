# New-UI backlog (sections Marco requested)

Received through the parent in a stream on 2026-12-10. Order of work set by the parent:
1) tools capsule (done, phase 4 closed) -> 2) phase 1 Reader Layout (done, verse number fixed)
-> 3) phase 2 Typography + spacing + glass on all surfaces -> 4) the sections below.

Rules that apply to every screen: only the four colours `#071B3B`, `#030711`, `#20C7E8`, `#123FCE`;
Cairo for UI, Van Dyck for scripture (Amiri stands in until Marco sends the file); RTL; Glass Cards,
Glass Buttons, Glass Icon Buttons, Unified Inputs, Progress Components, Unified Headers, Empty States,
Loading States, Bottom Navigation; uniform spacing; calm transitions; Android 10+ performance;
all numbers from real app data, never invented.

## Shared components still to build
- Empty States (needed by Plans, Search, Bookmarks, Highlights)
- Loading States
- Unified Inputs
- Progress Components
- Unified Headers (partly exists as `NxTopBar`)
- Bottom Navigation (`NxNavBar` exists; verify against the four colours)

## Screens
- [ ] Statistics / Progress (sec 12) - BLOCKED: no reading-time / minutes / streak data exists in
      `lib/app_state.dart`. Real data available: `recentReads`, `readChapters`, `bookmarks`,
      `Highlights`. Waiting on the parent's decision (add time tracking or build from what exists).
- [ ] Plans (sec 13)
- [ ] Search (sec 14)
- [ ] Books screen (sec 15)
- [ ] Home (sec 16) - work on order and sizes only; the empty-space decision waits for Marco.
- [ ] Module / lessons (sec 4)
- [ ] المنجلية hymn library (sec 3)
- [ ] Settings
- [ ] Bookmarks sheet - both states: empty and populated
- [ ] Setup / first-run onboarding (section 2, arrived last): clear steps; narrator chosen through
      cards; audio preview of the narrator when the feature exists; tidier preferences; clear
      current/remaining step indicator; fixed easy-to-reach continue button; designed Selected and
      Unselected states; no repeated information or user fatigue.

## Open questions with the parent
- Van Dyck: font file or the translation? Amiri stands in meanwhile.
- Statistics data gap (above).
- Go-ahead to clean out-of-palette colours on the older screens.
