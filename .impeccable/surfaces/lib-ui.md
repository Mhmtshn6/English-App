---
version: 1
slug: "lib-ui"
primary_target: "lib/ui"
related_targets: ["lib/main.dart"]
---

# Surface brief: Kelime Kilidi app (all Flutter screens + Android lock card)

Scope: whole app redesign (replacement world). Mode: Operate. Platform: android primary (Flutter, also iOS/web).
Audience/job: Turkish learners studying English words in 10-second bursts; next card one tap away; daily streak.
Constraints: Material 3 native controls, system font scaling, offline, dark theme first-class, no emoji-as-icon.
Owner delegated every decision; no decision page was served (attended probe skipped on the owner's explicit "bu iş sende").

## Direction contract

THESIS: Every answer lays a tile. The app is a çini panel (İznik tilework) that you glaze one word at a time; it refuses the category default of a purple seed-colour dashboard of equal cards with a progress ring and emoji tiles.

OWN-WORLD: Cool frit-white ground, cobalt (deep ink blue) as the committed shell colour, turquoise for the reveal and secondary, raised bole red only for the streak and wrong answers, İznik green for mastered. Night glaze in dark: cobalt-black ground, glaze colours lifted. Square tiles with a hairline ink outline and a four-petal rosette are the one ornament; everything else is plain Material 3. English headwords in Alegreya (calligraphic-humanist serif), all UI in Roboto.

STORY: The learner opens the app, sees today's panel half glazed and the streak, taps the one big "Çalış" action, answers ten cards, watches tiles fill, leaves. Words, packs, stats and settings are one tap away in the navigation bar.

FIRST VIEWPORT: Home on a phone (390x844): a cobalt header field (greeting, streak count with flame icon, freeze count) holding today's tile panel (daily goal as a grid of tiles, answered ones glazed); below on frit white, the next word as a framed tile card with level chip and listen button, then one full-width primary "Çalışmaya başla" button (largest action on screen), then a compact list of the four modes and the packs row. Navigation bar at the bottom.

FORM: grounded candidate 6 of 7 (İznik tile panel), seed:7017d9f0965387b7. Raises: split-flap board — layout never moves between card states, only contents change; labanotation — next-review interval drawn at proportional length; cassette j-card — a session is a fixed side of N slots that fills exactly.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
