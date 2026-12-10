# New-UI backlog — Marco's screen list + shared spec

Source: the parent relayed Marco's full spec block on 2026-12-10. This file is the order of work
for `lib/newui`. Nothing is pushed until all phases are done and Marco approves the renders.

## Shared spec (applies to every screen)

**Visual identity.** Dark navy base, cyan accent. Only the four colours `#071B3B`, `#030711`,
`#20C7E8`, `#123FCE`. No gold, no green, no purple. No new saturated blue: `#123FCE` stays in the
primary-button gradient and is not turned into a brighter blue elsewhere. Cairo for all UI;
Van Dyck (a Latin serif font, or the closest available serif) for English scripture; Arabic
scripture uses Amiri until Marco sends the Arabic scripture face.

**Liquid glass.** Real glass with calculated blur, quiet transparent borders, no exaggerated glow,
no distracting gradients. Buttons, cards and icons share one shape language.

**Layout and UX.** One set of margins and gaps, one icon size scale, one radius and one button
height. Information order fixed per screen. RTL correct. Usable on small screens.

**Functional integrity.** No change to app behaviour, no deleted content, no change to data
sources, no copy changes except where necessary, every button keeps its original job.

**Method per screen.** Read the current code and understand what the screen does -> review the
current design and name its weak points -> do the actual redesign -> review the diff -> confirm the
original behaviour still works -> move to the next screen.

## Status of shared pieces already built
- `NxSelectionToolbar` / `NxSelectionOverlay` — `lib/newui/selection.dart` (approved shape).
- `NxToolsCapsule` / `NxToolsSheet` — `lib/newui/tools.dart` (phase 4 closed).
- `NxReaderScreen` — `lib/newui/reader.dart`, verse number at the line start, legibility scrim +
  text shadow over backgrounds (ag19).
- `NxEmptyState` + `NxGlassButton` — `lib/newui/empty.dart`, `widgets.dart` (ag18).
- Still to build: Loading States, Unified Inputs, Progress Components, unified headers review.

## Phase 1 — the screens Marco named first
1. [ ] Agpeya / prayers — `agpeya_screen.dart`: distinct header; prayers as ordered visual cards;
       the existing round Agpeya icons used better; name + time + description on each card; the
       current or time-appropriate prayer marked without foreign colours; spacing, sizes and
       transition between prayers; quiet glass on interactive elements.
2. [ ] Reader — `reader_screen.dart`: scripture text is the centre of the screen; better book and
       chapter bar; reading controls reorganised; chapter navigation buttons; font/size/settings
       tools; audio player presentation; glass controls clear but not distracting.
3. [ ] Setup — `setup_screen.dart`: step order; reader/voice choice; choices as cards; current
       choice and each step's state clear; continue button and step transition; simple for a new
       user. Reference detail from the parent: welcome screen with a large mark, big title, two
       grey lines, small page dots, one wide button («Let's Get Started») and a small link under
       it; then a step indicator (Step 1/2/3) above a question and wide text-only option cards,
       with «Other» shaped differently and a small «Skip for now»; narrator choice as a 2x2 card
       grid, each card with icon, name, one-line description and a small tag, a radio circle,
       the selected card carrying a cyan border with its icon and tag tinted, everything else
       neutral, and a fixed bottom button that changes with the selection (disabled ->
       «Activate 1 Agent»-style enabled state).
4. [ ] المنجلية — `mangalia_screen.dart`: sections and topics organised; content and titles
       presented better; content types distinguished visually; hymn and doxology cards; navigation
       and playback tools where they exist; keep the Coptic character, do not turn it into a
       generic interface.
5. [ ] Modules — `module_screen.dart`: module header redesigned; lessons/children presented
       better; order and completion state clear; cards and images; unified buttons and icons;
       navigation inside the module.

## Phase 2 — supporting screens
6. [ ] Bookmarks — `bookmarks_screen.dart`: proper empty state, saved verses presented better,
       book/chapter information organised, delete / go-to / share buttons where they exist.
7. [ ] About — `about_screen.dart`: information reorganised; identity, logo and version; info
       sections and links; unified cards and buttons.
8. [ ] Placeholders — `placeholders.dart`: one shape for unfinished screens, professional empty
       states, each section's purpose explained, and avoid copying the same design mechanically
       into every screen.

## Phase 3 — screens already started
9. [ ] Home — `home_screen.dart`: hero section review, continue reading, main shortcuts, balance
       between content and empty space, images and backgrounds.
10. [ ] Bible — `bible_screen.dart`: Old and New Testament presentation, book cards, search and
        categories, movement between book and chapter.
11. [ ] Search — `search_screen.dart`: search field, results presentation, matching words
        highlighted inside the text, no-results and loading states.
12. [ ] Reading plans — `plan_screen.dart`: current plan, plan cards, reading progress and daily
        tasks, unified progress components.
13. [ ] Statistics — `progress_screen.dart`: statistics presentation, charts and indicators,
        achievements and reading history, important numbers without clutter. BLOCKED: the app has
        no reading-time or streak data (`lib/app_state.dart` has `recentReads`, `readChapters`,
        `bookmarks`, `Highlights`). Waiting on Marco's decision.
14. [ ] Video diagnostics — `video_diag_screen.dart`: a technical screen, Liquid Glass not
        required. Only: better information order, clear running/error states, diagnostic data
        stays easy to read.

## Copy rule
Any text Marco wrote himself (titles, buttons, messages) is kept exactly, never shortened or
reworded. Anything he did not write is written by me in short, clear sentences. Empty-state copy
should reuse strings the app already has (`library_screen.dart`, `highlights.dart`,
`search_screen.dart`) instead of inventing new wording.

## Open questions with the parent
- Statistics data gap (above).
- Narrator names for the setup screen: Marco's exact names, or placeholder data marked as temporary.
- Go-ahead to clean out-of-palette colours on the older screens.

## Real reciter / voice data (never invent these)
All names below already exist in the code, so use the constants, not retyped strings:
- `lib/tracks.dart`: `kReaderBarsoumName = 'برسوم القمص إسحق'`, `kReaderNosshyName = 'د. عادل نصحي'`,
  `kReaderDramaName = 'الكتاب المقدس الدرامي'`, `kReaderOnav = 'الترجمة العربية الجديدة'`.
- `lib/hosted_audio.dart` reciter map keys, exactly: `'برسوم القمص إسحق'`, `'بولس ملاك'`,
  `'فريق الشهيد العظيم أبو فام'`, `'ساتر ميخائيل'`, `'جرجس فلتاؤس'`, `'عادل ماهر'`.

Naming rules Marco stressed:
- The full name on one line, never wrapped onto two lines.
- Never «أبونا» anywhere, and never «القمص برسوم» on its own.
- Reciter circles: transparent circles with space between them, app colours only, no numbers, all of
  them fit the screen without scrolling.
- The selected circle's state is navy.

## Glass values taken from Marco's references (measured, not guessed)

Card — codepen `jkantner/GgRagRY` ("Frosted Glass Card"), `.card--glass`:
- `backdrop-filter: blur(12px)`
- fill `linear-gradient(90deg, rgba(255,255,255,0.20), rgba(255,255,255,0.05))`
- `::before` 1px solid white masked with `linear-gradient(135deg, white, transparent 50%)` (top highlight)
- `::after` 1px solid tint masked with `linear-gradient(135deg, transparent 50%, white)` (bottom edge)
- shadow `rgba(0,0,0,0.10) 0 4px 6px`; radius 1em; RTL mirrors the gradient with `-90deg`.

Button — freefrontend "Liquid Glass Conic Refraction Action Button":
- fill `linear-gradient(-75deg, rgba(255,255,255,0.05), rgba(255,255,255,0.20), rgba(255,255,255,0.05))`
- `border-radius: 999vw` (pill); border width clamp(1px, 0.0625em, 4px)
- shadows `inset 0 2px 2px rgba(0,0,0,0.05)`, `inset 0 -2px 2px rgba(255,255,255,0.5)`,
  `0 4px 2px -2px rgba(0,0,0,0.2)`, `inset 0 0 1.6px 4px rgba(255,255,255,0.2)`
- `backdrop-filter: blur(4px)`; active: `scale(0.975)` and blur drops to `0.01em`, and the wrapper
  tilts `rotate3d(1,0,0,25deg)`.

Implemented in `lib/newui/glass_demo.dart` (`NxGlass.card` / `NxGlass.button`), rendered as the
phase-0 component sheet `ag29-glass-system`. Flutter has no inset `BoxShadow`, so the inner specular
is a white shadow at `offset(0,-2)` alpha 0.35 over a black shadow at `offset(0,4)`.
