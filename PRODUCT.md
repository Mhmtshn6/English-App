# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

(Flutter; the same code also ships to iPhone and to the web at mehmetsahin.store/oyunlar/kelime-kilidi/. Android is the primary target because the lock-screen card only exists there. Inferred from the codebase and the owner's requests.)

## Users

Turkish speakers learning English vocabulary on their phone: from beginners (A1) to people preparing for the YDS / YÖKDİL and IELTS exams. They study in short bursts during the day — on the bus, between classes, every time they unlock the phone — not in long desk sessions. The interface language is Turkish. (Inferred from the brief "kilit ekranında kelime çıkacak, temel amaç kelime ve dil öğrenme" and the YDS/IELTS pack requests.)

## Product Purpose

Make vocabulary stick through tiny daily repetitions. Success = the user comes back every day (streak), answers due reviews, and watches words move from "yeni" to "öğrenildi".

## Positioning

The word comes to you: a card on the lock screen every time the phone is unlocked, backed by spaced repetition (Leitner, 10 min → 90 days) — not an app you have to remember to open. Works fully offline with bundled packs; more packs download once.

## Operating Context

- Daily loop: unlock phone → lock-screen card → Biliyorum / Emin değilim / Bilmiyorum; or open app → study 10 cards in one of 4 modes (Kartlar, Quiz, Ters Quiz, Yazma).
- Streak reminder notification in the evening ("Serin tehlikede").
- Word list browsing/search, adding own words, downloading packs (A1–C1, YDS, IELTS, phrasal verbs, günlük kalıplar).
- Stats: daily streak + freeze, know-streak, XP/level, badges, 7-day chart, 15-week heatmap.

## Capabilities and Constraints

- Flutter 3.x, Material 3, shared_preferences; no backend, no accounts.
- Free online helpers (dictionaryapi.dev, MyMemory, Tatoeba).
- Must work offline; must stay free for the owner (no paid APIs by default).
- Native Android lock-screen card (Kotlin layout, separate from Flutter) and home/lock widgets.
- Owner hosts the web build on an ASP.NET static site; base path /oyunlar/kelime-kilidi/.

## Brand Commitments

- Name: "Kelime Kilidi" (kelime = word, kilit = lock). Turkish, informal, encouraging voice ("sen" form).
- No other visual commitments; owner delegated all design decisions ("ekip lideri bu iş sende").

## Evidence on Hand

- 1,322 original words with Turkish meanings and translated example sentences (tool/packs_src/), growing.
- No testimonials, user counts, or ratings exist; never invent them.

## Product Principles

1. The next word is always one tap away — studying beats browsing.
2. Seconds, not sessions: every screen respects a 10-second attention span.
3. Progress must be felt: streaks and mastery are visible, honest, never fake.
4. Offline first; the internet only adds.
5. Turkish-first copy, English is the content.

## Accessibility & Inclusion

Text must scale with the system font size; touch targets ≥ 48 dp; status never by colour alone (inferred; no explicit standard set by the owner).
