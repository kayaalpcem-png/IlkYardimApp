# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & Run

```bash
# Build for simulator
xcodebuild -project IlkYardimApp.xcodeproj -scheme IlkYardimApp \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build

# Open in Xcode
open IlkYardimApp.xcodeproj
```

- Target: iOS 17+, Swift 5, SwiftUI
- No external dependencies — fully offline, no SPM/CocoaPods
- No test target currently configured
- Bundle ID: `com.ilkyardim.app`
- Display name: "İlk Yardım"

## Architecture

SwiftUI app with MVVM-lite pattern. Three tab modules sharing a single `DataManager` passed via `.environmentObject()`.

**Data flow:** JSON files (Bundle resources) → `DataManager` (ObservableObject) → Views

### Key Files

| File | Role |
|------|------|
| `IlkYardimApp/IlkYardimAppApp.swift` | App entry, disclaimer gate via `@AppStorage("hasSeenDisclaimer")` |
| `IlkYardimApp/ViewModels/DataManager.swift` | Central state: loads JSON, manages UserDefaults persistence for all progress |
| `IlkYardimApp/Extensions.swift` | `Color(hex:)`, `appBackground()` modifier, `ShakeEffect` geometry effect |

### Three Modules (Tabs)

1. **SummaryView** — 15 topic cards with swipe (TabView .page), dot indicator, "Okudum" toggle
2. **FlashcardView** — 179 cards with 3D flip animation, category filter pills, search bar, "Öğrendim" toggle
3. **QuizView** — 130 multiple choice questions, correct/wrong animations, auto-advance, result screen

### Persistence (UserDefaults)

All persisted via `DataManager` with JSON-encoded `Set<Int>` and `[Int: String]`:
- `readSummaries`, `knownFlashcards`, `quizAnswers`, `quizCorrectCount`, `quizWrongCount`
- `hasSeenDisclaimer` (AppStorage in App struct)

### Data Files

`IlkYardimApp/Resources/` contains the Bundle-included copies of `data/*.json`:
- `summaries.json` — 15 items: `{id, icon, title, color, body}`
- `flashcards.json` — 179 items: `{id, category, icon, color, front, back}`
- `questions.json` — 130 items: `{id, category, question, optionA-D, correctAnswer}`

## Design Conventions

- **Background:** Dark gradient `#0a0a1a → #1a1a3e`, applied via `.appBackground()` modifier
- **Colors:** Each category has a hex color in JSON; use `Color(hex:)` extension
- **Animations:** 3D rotateY for flip, scale pop for correct answer, `ShakeEffect` for wrong
- **Haptics:** `UIImpactFeedbackGenerator` on swipe/flip, `UINotificationFeedbackGenerator` on answer
- **Language:** All UI text is Turkish — use `Locale(identifier: "tr")` for string operations (İ/ı, Ş/ş)
- **Text rendering:** `\n` in JSON body/back fields renders as newlines; `•` and `→` display as-is

## Legal

App shows a one-time disclaimer (DisclaimerView) on first launch:
- Educational purpose, not a substitute for professional medical advice
- Call 112 in real emergencies
- Original content protected under FSEK 5846
- © 2026 İlk Yardım App. All rights reserved.
