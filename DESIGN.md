---
name: Kelime Kilidi
description: An İznik tile panel you glaze one English word at a time.
colors:
  cobalt: "#1C3D8F"
  cobalt-night: "#9DB4FF"
  field: "#17337C"
  field-night: "#15214A"
  on-primary: "#FFFFFF"
  on-primary-night: "#0B1638"
  primary-container: "#DCE4FA"
  primary-container-night: "#233670"
  on-primary-container: "#0F2360"
  on-primary-container-night: "#DCE4FA"
  turquoise: "#0E7A7B"
  turquoise-night: "#5CD0CB"
  secondary-container: "#D3F0EE"
  secondary-container-night: "#0E4746"
  on-secondary-container: "#00403F"
  on-secondary-container-night: "#C8F3F0"
  bole: "#BF3026"
  bole-night: "#FF8A7A"
  on-bole-night: "#4A0700"
  green: "#26734A"
  green-night: "#6FD69A"
  unsure: "#9A5B00"
  unsure-night: "#F2B65A"
  on-grade: "#FFFFFF"
  on-grade-night: "#0B1020"
  on-field: "#FFFFFF"
  on-field-night: "#F1F4FC"
  on-field-muted: "#C9D5F5"
  on-field-muted-night: "#B5C2E8"
  on-field-bole: "#FF9C8C"
  on-field-turquoise: "#9EE7E3"
  on-field-warn: "#FFC9C0"
  pigment-cobalt: "#1F4AA8"
  pigment-turquoise: "#1497A0"
  pigment-bole: "#C8372D"
  pigment-green: "#2E8552"
  pigment-ochre: "#D08A1E"
  frit: "#FFFFFF"
  frit-night: "#EEF2FA"
  ink: "#1A2233"
  ink-night: "#0B1020"
  surface: "#F3F5F9"
  surface-night: "#0D1324"
  on-surface: "#151C2B"
  on-surface-night: "#E7ECF7"
  on-surface-variant: "#4A5468"
  on-surface-variant-night: "#B2BCD3"
  surface-container: "#FFFFFF"
  surface-container-night: "#162036"
  surface-container-high: "#E9EDF5"
  surface-container-high-night: "#1C2742"
  surface-container-highest: "#DDE3EE"
  surface-container-highest-night: "#243150"
  nav-surface: "#FFFFFF"
  nav-surface-night: "#111A2D"
  outline: "#8A94A8"
  outline-night: "#5B6684"
  outline-variant: "#D3D9E5"
  outline-variant-night: "#2C3756"
typography:
  headword-hero:
    fontFamily: "Alegreya"
    fontSize: "44px"
    fontWeight: 700
    lineHeight: 1.1
  headword:
    fontFamily: "Alegreya"
    fontSize: "40px"
    fontWeight: 700
    lineHeight: 1.1
  headword-inline:
    fontFamily: "Alegreya"
    fontSize: "22px"
    fontWeight: 700
  display:
    fontFamily: "Roboto"
    fontSize: "36px"
    fontWeight: 800
    lineHeight: 1.22
    letterSpacing: "0px"
  headline:
    fontFamily: "Roboto"
    fontSize: "28px"
    fontWeight: 700
    lineHeight: 1.29
    letterSpacing: "0px"
  headline-small:
    fontFamily: "Roboto"
    fontSize: "24px"
    fontWeight: 700
    lineHeight: 1.33
    letterSpacing: "0px"
  title-large:
    fontFamily: "Roboto"
    fontSize: "22px"
    fontWeight: 700
    lineHeight: 1.27
    letterSpacing: "0px"
  title:
    fontFamily: "Roboto"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.5
    letterSpacing: "0.15px"
  body-large:
    fontFamily: "Roboto"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "0.5px"
  body:
    fontFamily: "Roboto"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.43
    letterSpacing: "0.25px"
  body-small:
    fontFamily: "Roboto"
    fontSize: "12px"
    fontWeight: 400
    lineHeight: 1.33
    letterSpacing: "0.4px"
  label:
    fontFamily: "Roboto"
    fontSize: "14px"
    fontWeight: 500
    lineHeight: 1.43
    letterSpacing: "0.1px"
  label-medium:
    fontFamily: "Roboto"
    fontSize: "12px"
    fontWeight: 500
    lineHeight: 1.33
    letterSpacing: "0.5px"
rounded:
  bar: "4px"
  level-chip: "6px"
  chip: "8px"
  field: "12px"
  control: "14px"
  card: "16px"
  frame: "20px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  gutter: "20px"
  xl: "24px"
components:
  button-primary:
    backgroundColor: "{colors.cobalt}"
    textColor: "{colors.on-primary}"
    typography: "{typography.title}"
    rounded: "{rounded.control}"
    height: "52px"
  button-primary-hero:
    backgroundColor: "{colors.cobalt}"
    textColor: "{colors.on-primary}"
    typography: "{typography.title}"
    rounded: "{rounded.control}"
    height: "60px"
  button-primary-night:
    backgroundColor: "{colors.cobalt-night}"
    textColor: "{colors.on-primary-night}"
  button-outlined:
    textColor: "{colors.cobalt}"
    rounded: "{rounded.control}"
    height: "52px"
  button-tonal:
    backgroundColor: "{colors.secondary-container}"
    textColor: "{colors.on-secondary-container}"
    rounded: "{rounded.control}"
    height: "64px"
  grade-dont-know:
    backgroundColor: "{colors.bole}"
    textColor: "{colors.on-grade}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    padding: "8px 4px"
    height: "64px"
  grade-unsure:
    backgroundColor: "{colors.unsure}"
    textColor: "{colors.on-grade}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    padding: "8px 4px"
    height: "64px"
  grade-know:
    backgroundColor: "{colors.green}"
    textColor: "{colors.on-grade}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    padding: "8px 4px"
    height: "64px"
  level-chip:
    textColor: "{colors.cobalt}"
    typography: "{typography.label-medium}"
    rounded: "{rounded.level-chip}"
    padding: "3px 8px 3px 4px"
  card:
    backgroundColor: "{colors.surface-container}"
    rounded: "{rounded.card}"
  tile-frame:
    backgroundColor: "{colors.surface-container}"
    rounded: "{rounded.frame}"
  option-tile:
    backgroundColor: "{colors.surface-container}"
    textColor: "{colors.on-surface}"
    typography: "{typography.title}"
    rounded: "{rounded.control}"
    padding: "12px 16px"
    height: "56px"
  input:
    rounded: "{rounded.field}"
  header-field:
    backgroundColor: "{colors.field}"
    textColor: "{colors.on-field}"
    padding: "12px 20px 22px 20px"
  nav-bar:
    backgroundColor: "{colors.nav-surface}"
    typography: "{typography.label-medium}"
  nav-bar-night:
    backgroundColor: "{colors.nav-surface-night}"
  nav-indicator:
    backgroundColor: "{colors.primary-container}"
  lock-card:
    backgroundColor: "{colors.field}"
    textColor: "{colors.on-field}"
    rounded: "{rounded.frame}"
    padding: "24px"
---

# Design System: Kelime Kilidi

## Overview

**Creative North Star: "The Glazing Panel"**

Every answer lays a tile. The app is an İznik çini panel that the learner glazes one word at a time: a cobalt header field holds today's goal as a grid of square tiles, and each answer fires one more tile from bare outline to glazed cobalt or turquoise. Everything outside that panel is plain, quiet Material 3 on a cool frit-white ground, so the tile is the only ornament and it always means progress.

The system is dense in the way a phone study tool must be: one big action per screen, a framed word card, compact lists. Layout is built like a split-flap board. The word sits in the same place in every card state, the meaning area is reserved before it is revealed, and the action area under the card has a fixed height, so only the contents change. Dark mode is a night glaze, not an inversion: a cobalt-black ground with every glaze colour lifted, while the tile pigments themselves stay exactly the same, because a real tile is the same colour at night.

The build rejects the category default it was briefed against: a purple seed-colour dashboard of equal cards with a progress ring and emoji tiles. Status always pairs colour with an icon or a label.

**Key Characteristics:**
- Committed cobalt shell (header field, primary actions, lock screen card) on a cool frit-white or cobalt-black ground.
- One ornament: the square tile with a hairline ink outline and a four-petal rosette, used for progress and as the corner mark of the word frame.
- English headwords in Alegreya; all Turkish UI in Roboto.
- Flat surfaces with hairline borders; depth comes from tone, not shadow.
- Fixed layout across card states; motion is short, one-shot and removed under reduced motion.

## Colors

A four-glaze İznik palette (cobalt, turquoise, bole red, İznik green) over cool neutrals, with separate theme-independent pigments for the tiles.

### Primary
- **İznik Cobalt** (cobalt / cobalt-night): the committed shell colour. Primary buttons, selected icons, links, progress bars, the word frame's double rule at 40% alpha, earned badges.
- **Cobalt Field** (field / field-night): the deep header field on Home and Onboarding, and the full background of the Android lock screen card. Text on it uses the on-field family, never the surface text colours.
- **Cobalt Wash** (primary-container): the navigation indicator and earned-badge backgrounds.

### Secondary
- **Reveal Turquoise** (turquoise / turquoise-night): the colour of revealing. The Turkish meaning, the 40×3 rule above it, text selection at 30% alpha, freeze counts, and the lock card's reveal button.
- **Turquoise Wash** (secondary-container): tonal buttons ("Anlamını göster") and the lock-screen promo card.

### Tertiary
- **Bole Red** (bole / bole-night): raised red for urgency and the present moment. The streak flame, wrong answers and the "Bilmiyorum" grade, the goal line on the 7-day chart, today's cell outline in the heatmap. It is also the Material error colour.

### Status
- **İznik Green** (green / green-night): mastered and correct. "Biliyorum", correct quiz options, finished sessions.
- **Kiln Amber** (unsure / unsure-night): "Emin değilim" only.

### On-Field
- **Field White** (on-field), **Field Haze** (on-field-muted): text and secondary text on the cobalt field; on-field-muted at 55% alpha also outlines unglazed tiles on the field.
- **Ember** (on-field-bole), **Ice** (on-field-turquoise), **Warning Blush** (on-field-warn): the streak, freeze and at-risk counters on the field. These three are identical in light and dark.

### Pigments (tile glazes, theme-independent)
- **Tile Cobalt** (pigment-cobalt), **Tile Turquoise** (pigment-turquoise): the two glazes that alternate across the daily panel and the onboarding strip; in the heatmap turquoise means "studied", cobalt means "goal met".
- **Tile Bole** (pigment-bole), **Tile Green** (pigment-green), **Tile Ochre** (pigment-ochre): session-strip tiles for wrong, known and unsure answers, and the rosette's centre dot (bole).

### Neutral
- **Frit** (frit / frit-night): the unglazed tile ground.
- **Tile Ink** (ink / ink-night): the tile outline, drawn at 40 to 55% alpha.
- **Cool Paper** (surface / surface-night): scaffold and app bar background.
- **Slip White** (surface-container / surface-container-night): cards, the word frame, option tiles.
- **Deep Ink Text** (on-surface), **Slate Text** (on-surface-variant): primary and secondary text.
- **Hairline** (outline-variant): card borders and dividers. **Outline** (outline): locked badge icons, scrollbar thumb at 50%.
- **Bar White** (nav-surface / nav-surface-night): the navigation bar and rail.

### Named Rules
**The Pigment Is Not Themed Rule.** Tile glazes come from the pigment set and never change with brightness. Only the surrounding UI colours switch between light and night.

**The Bole Means Now Rule.** Bole red marks the streak, wrong answers, the goal line and today. It is never decoration and never a neutral category colour.

**The Never Colour Alone Rule.** Every coloured status carries an icon, a label or a shape: the level chip has its name, grade buttons have icons, quiz options get a check or cross icon with a semantic label.

## Typography

**Display Font:** Alegreya (bundled, OFL), English headwords only
**Body Font:** Roboto (platform default) for every Turkish UI string
**Label/Mono Font:** none distinct

**Character:** A calligraphic humanist serif carries the English word as the content; a neutral grotesque carries the Turkish interface around it. The contrast tells the learner at a glance which text is the thing to learn.

### Hierarchy
- **Headword Hero** (Alegreya 700, 44, line-height 1.1): the word on the study card and on the Android lock card.
- **Headword** (Alegreya 700, 40, 1.1): the default headword, quiz cards. The same style is set at 38 (Home next word), 30 (typing result) and 26 (the typing field itself).
- **Headword Inline** (Alegreya 700, 22): English options in the reverse quiz.
- **Display** (Roboto 800, 36, 1.22): the daily count on the cobalt field ("Bugün 3 / 10").
- **Headline** (Roboto 700, 28, 1.29): Turkish prompts in reverse quiz and typing; the stats level uses it at 800.
- **Headline Small** (Roboto 700, 24, 1.33): the revealed Turkish meaning, in turquoise.
- **Title Large** (Roboto 700, 22, 1.27): app bar titles, the greeting, fact numbers (at 800).
- **Title** (Roboto 600, 16, 1.5): list titles, option text, button labels (at 700), section titles (at 700).
- **Body Large / Body / Body Small** (Roboto 400; 16, 14, 12): example sentences in italic body-large, hints and subtitles in body, fact captions in body-small.
- **Label** (Roboto 500, 14): part-of-speech labels, grade button labels at 700.
- **Label Medium** (Roboto 500, 12): navigation labels (700 selected, 500 otherwise) and the level chip at 700.

All sizes are logical pixels scaled by the system font size; nothing pins text scale.

### Named Rules
**The Two Languages Rule.** English content is Alegreya, Turkish UI is Roboto. Never set a Turkish label in Alegreya, never set an English headword in Roboto. The one exception in the build is the "Kelime Kilidi" wordmark on onboarding (Alegreya 800, 42).

## Layout

Single column, phone first. Screens use a 20 px gutter (Home, Stats, Packs, word details) or 16 px (study, Words, Settings), with 8, 12 and 16 px gaps between blocks and 24 px above each section title. On wide screens every body is centred in a readable column of 640 px max (560 on onboarding).

Navigation switches at 600 dp width: a bottom NavigationBar below it, a NavigationRail with all labels plus a 1 px vertical divider at 600 and above. The system Back key returns to the Home tab before leaving the app.

Home opens with the full-bleed cobalt header field (greeting, streak and freeze counters, the daily count, the tile panel), then the framed next word, then a single 60 px primary button, then compact lists of modes and packs.

The study screen fills the remaining height with the word frame when it fits (460 px needed for cards, 640 for quiz, times the text scale) and otherwise drops into a scrolling list with a 300 px frame. The action area under the card is a fixed 72 px box, so revealing a word never moves anything. The session strip of tiles sits in the app bar bottom.

Tile grids size themselves: the daily panel uses 10 columns up to a goal of 20 and 12 above, tiles up to 34 px with 4 px gaps; the session strip tiles are up to 18 px with 3 px gaps; heatmap cells up to 30 px.

## Elevation & Depth

The system is flat. Cards have elevation 0 and a hairline outline-variant border; the word frame uses a 1.5 px cobalt rule at 40% alpha. Depth comes from tone: the cobalt field against the paper ground, slip-white containers on cool paper, and in dark mode progressively lighter cobalt-black containers. The app bar gains elevation 1 only when content scrolls under it, with the surface tint disabled. The only shadows in the build are Material's own defaults on the floating action button, the floating snackbar, dialogs and the bottom sheet.

### Named Rules
**The Hairline Not Shadow Rule.** A container is separated by a 1 px hairline or by tone, never by a custom drop shadow.

## Shapes

Gently rounded rectangles throughout, stepping up with size: 4 px bars and progress tracks, 6 px level chips, 8 px Material chips, 12 px inputs and info boxes, 14 px buttons, option tiles and badges, 16 px cards, 20 px for the word frame and the lock card. The tile is the signature silhouette: a square with corners at 12% of its side, quarter circles in each corner so neighbouring tiles form a new rosette, four oval petals, a bole centre dot, and a 1 px ink outline. Below 14 px the tile simplifies to a plain inset square. An unglazed tile is outline only.

## Components

### Buttons
Large, confident, thumb-sized.
- **Shape:** gently rounded (14 px).
- **Primary:** filled cobalt with white label (night: lifted cobalt with deep navy label), title type at 700, 52 px minimum height; the one main action per screen is full width at 60 px.
- **Tonal:** turquoise-wash fill for the reveal action ("Anlamını göster", 64 px) and pack downloads.
- **Outlined:** 52 px, used as the quieter partner ("Bilmiyorum" next to "Kontrol et").
- **Hover / Focus / Press:** Material 3 state layers; no custom transitions.

### Grade Buttons (signature)
Three equal filled buttons in a row: bole "Bilmiyorum" with a cross, amber "Emin değilim" with a question mark, green "Biliyorum" with a check. 64 px tall, icon 22 px over a two-line label, 4 px between them. The label colour is white in light mode and deep ink in night mode, so the lifted night glazes stay legible.

### Chips
- **Level chip:** a 6 px rounded tag with a 1 px border in the level colour at 45% alpha, fill at 8%, an 8 px colour swatch and the level name in label-medium 700. A1/A2 green, B1/B2 cobalt, YDS/IELTS turquoise, others slate. The build currently gives C1 bole red; that conflicts with The Bole Means Now Rule and is recorded as drift, not as a pattern to repeat.
- **Filter chips:** Material ChoiceChip and FilterChip at 8 px radius for word-list filters.

### Cards / Containers
- **Corner Style:** 16 px.
- **Background:** slip white (surface-container).
- **Shadow Strategy:** none; see Elevation & Depth.
- **Border:** 1 px outline-variant hairline.
- **Internal Padding:** list tiles at 16 px horizontal; lists inside a card are separated by dividers indented 56 px.

### Word Frame (signature)
The framed word card: slip-white fill, 20 px corners, a 1.5 px cobalt rule at 40% alpha, and a 14 px glazed cobalt tile in each corner, inset 8 px. Tapping the frame reveals the meaning; the meaning cross-fades in under a 40×3 turquoise rule while the headword stays still.

### Tile Panel (signature)
The daily goal drawn as a grid of tiles on the cobalt field. Answered tiles alternate cobalt and turquoise glaze; the rest are bare outlines in field haze. The newest tile plays a one-time "out of the kiln" scale and fade. It is exposed to screen readers as one sentence ("Günlük hedef: N cevaptan M tamam").

### Quiz Options
Full-width 14 px rounded rows, 56 px minimum, slip white with a hairline. After answering, the right option turns green and the picked wrong one turns bole (2 px border, 12% fill, check or cross icon); the others dim to 55% opacity.

### Inputs / Fields
- **Style:** Material outlined text field, 12 px radius.
- **Focus:** Material 3 default, cobalt cursor and handles, turquoise selection at 30%.
- **Typing answer:** the field text is set as a headword (Alegreya 700, 26).

### Navigation
Four destinations (Ana sayfa, Kelimeler, İlerleme, Ayarlar) with outlined icons that switch to rounded filled icons when selected. Bar and rail sit on bar white (night: deep navy) with a cobalt-wash indicator; labels are label-medium, 700 when selected. Bottom bar under 600 dp, rail with all labels at 600 dp and wider.

### Header Field Counters
On the cobalt field, the streak and freeze counts sit in 40 px tall pills with a 10 px radius and an on-field-muted outline at 35%: a 20 px icon (flame in ember, or warning blush when the streak is at risk; snowflake in ice) and the number in title 800.

### Android Lock Card
The native lock screen reuses the world without Flutter: a full cobalt-field background, a 20 px rounded card of white at 12% alpha with a 1.5 px white rule at 30%, the headword in Alegreya bold 44 sp, the meaning in on-field turquoise 28 sp bold, a 60 dp turquoise reveal button, and three 14 dp rounded grade buttons in bole, amber and green at 64 dp.

### Snackbar
Floating, lifted 104 px from the bottom edge so it never covers the grade buttons, with a leading icon and a 2.8 s duration.

## Do's and Don'ts

### Do:
- **Do** keep the cobalt field as the only full-bleed saturated surface on a screen; everything else sits on cool paper or slip white.
- **Do** use the pigment set for every tile, and keep tile colours identical in light and dark.
- **Do** keep layout fixed between card states: reserve the meaning space and keep the 72 px action area constant.
- **Do** give every main action at least 52 px height (60 px for the screen's primary action, 64 px for grade and reveal buttons).
- **Do** pair every status colour with an icon or a label, and give every tile grid a single screen-reader sentence.
- **Do** centre content in a 640 px readable column and switch to the navigation rail at 600 dp.
- **Do** drop every animation to zero duration when the system asks for reduced motion.

### Don't:
- **Don't** use emoji as icons; the build uses Material rounded and outlined icons only.
- **Don't** set Turkish UI text in Alegreya or English headwords in Roboto.
- **Don't** use bole red for decoration or as a neutral category colour.
- **Don't** add drop shadows to cards or containers; separate them with a hairline or tone.
- **Don't** add a second ornament beside the tile and its rosette.
- **Don't** convey status by colour alone.
