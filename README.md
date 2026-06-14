# Peblo AI Story Buddy & Quiz Component

A Flutter implementation of the Peblo intern challenge — a single-screen, kid-friendly app that narrates a story via TTS and follows up with a data-driven interactive quiz.

---

## Framework Choice

**Flutter + BLoC**

Flutter was chosen for its single codebase targeting both Android and iOS, which matters for Peblo's cross-platform audience. BLoC was chosen over Provider/Riverpod because the app has two independent but coordinated state machines (audio playback and quiz) — BLoC's strict event→state flow makes the coordination explicit and testable, with zero risk of accidental cross-state mutation.

---

## Audio → Quiz Transition

The transition is entirely event-driven with no timers or polling:

1. `StoryBloc` registers a `setCompletionHandler` on `FlutterTts` during `_initTts()`
2. When TTS finishes, the handler fires `add(StoryAudioFinishedEvent())` into the BLoC
3. `StoryBloc` emits `StoryFinishedState`
4. A `BlocListener<StoryBloc>` in `StoryScreen` catches `StoryFinishedState` and does two things simultaneously:
   - Fires `RevealQuizEvent` on `QuizBloc` (state: `QuizHiddenState` → `QuizVisibleState`)
   - Calls `_quizReveal.forward()` on the `AnimationController`
5. The quiz section renders with a 600ms fade + slide-up animation (`FadeTransition` + `SlideTransition`)

This means the quiz appears exactly when audio ends — no fixed delay, works regardless of story length.

---

## Data-Driven Quiz

`QuizModel.fromJson()` deserializes any JSON object with `question`, `options` (array), and `answer` fields:

```dart
factory QuizModel.fromJson(Map<String, dynamic> json) {
  return QuizModel(
    question: json['question'] as String,
    options: List<String>.from(json['options'] as List),
    answer: json['answer'] as String,
  );
}
```

The UI renders options with `List.generate(quizData.options.length, ...)` — so 3, 4, or 5 options work with zero code changes. Letter labels (A, B, C, D, E) are pre-defined up to 5 and indexed dynamically. Swapping in a completely different question from the backend requires only changing the JSON object passed to `QuizModel.fromJson()`.

---

## Caching Approach

The current implementation uses the device's native TTS engine (`flutter_tts`) which runs entirely on-device — no network call, no audio file to cache.

For a future ElevenLabs or remote audio integration, the approach would be:
- Use `flutter_cache_manager` to cache the MP3 by a stable cache key (e.g. story ID + voice ID)
- On first load: fetch → write to cache → play from local path
- On subsequent loads: read from cache directly, skip network entirely
- Cache invalidation: TTL-based (e.g. 7 days) or version-keyed from the backend response

---

## Audio Loading & Failure States

`StoryBloc` models five explicit states:

| State | UI |
|---|---|
| `StoryIdleState` | "🔊 READ ME A STORY!" button |
| `StoryLoadingState` | "⏳ LOADING..." disabled button |
| `StoryPlayingState` | "🔊 READING..." disabled button + antenna glows red on Pip |
| `StoryFinishedState` | "✅ STORY DONE!" disabled button + quiz reveals |
| `StoryErrorState` | Error card with message + "🔄 TRY AGAIN" button |

Failure is caught in two places:
- `try/catch` around `_initTts()` and `_tts.speak()` in `_onPlay`
- `_tts.setErrorHandler()` which fires `StoryAudioErrorEvent` for mid-playback failures

`RetryStoryEvent` calls `_tts.stop()` first to clean up any partial state before replaying. `close()` also calls `_tts.stop()` to prevent audio leaking after the BLoC is disposed.

---

## Performance Profiling

Profiled in Flutter DevTools **Profile mode** on a mid-range emulator during the full flow (TTS → quiz reveal animation → shake animation → confetti).

![Performance Frame Chart](assets/performance.png)

**Results: 59 FPS average, engine: Impeller**

The few jank frames (orange) occur during the initial quiz reveal when the `AnimationController` starts alongside the confetti particle system initializing. This is a one-time cost on first reveal, not a recurring stutter.

**Optimizations applied:**

- `_GridPainter` and `_DashedLinePainter` both return `shouldRepaint → false` — the background never repaints on state changes
- `BlocListener` is separated from `BlocBuilder` — side-effects (confetti, animation trigger) do not cause widget rebuilds
- `BlocBuilder` scopes are tight — only the button, buddy section, and quiz section rebuild independently; the story card and header never rebuild
- `PipCharacter` uses `CustomPaint` with `shouldRepaint` guarded by `isHappy` and `isPlaying` — only repaints on actual state change
- Confetti tuned to `numberOfParticles: 30` and `emissionFrequency: 0.05` — sufficient for delight without overloading the raster thread on low-end devices
- All UI is `CustomPaint` / vector — zero heavy image assets decoded at runtime

---

## Lightweight on Mid-Range Android

Peblo's primary audience is children on ~3GB RAM Android devices. Every decision was made with that constraint in mind:

- **Zero image assets** — Pip the robot character is fully drawn with `CustomPaint` (canvas primitives), no PNG/SVG decode overhead
- **On-device TTS** — `flutter_tts` uses the Android system TTS engine, no network dependency, no audio file buffering
- **No unnecessary packages** — dependencies are minimal: `flutter_bloc`, `equatable`, `flutter_tts`, `confetti`, `google_fonts`
- **`google_fonts` network load** — fonts are fetched once and cached by the package automatically; no re-download on subsequent launches
- **Particle count tuned** — confetti at 30 particles keeps the raster thread clear on devices without a dedicated GPU
- **`RepaintBoundary` natural isolation** — the `Stack` structure (background / content / confetti overlay) naturally isolates repaint regions

---

## AI Usage & Judgment

AI assistance was used to scaffold the initial BLoC boilerplate (events, states, handlers) and to generate the `CustomPaint` geometry for the Pip robot character.

**One suggestion rejected:** The AI initially suggested using a global `FlutterTts` singleton instantiated in `main.dart` and passed down via `InheritedWidget`. This was rejected because it removes lifecycle control from the BLoC — if the BLoC is closed (e.g. screen popped), `_tts.stop()` would never be called, leaking audio playback. Keeping `FlutterTts` as a private field inside `StoryBloc` ensures it is always stopped and cleaned up in `close()`.

**What didn't work:** The first shake implementation used `setState()` with a raw `Timer` to toggle an offset value. This caused jank because `setState()` triggered full widget subtree rebuilds on every animation frame. Replaced with `AnimationController` + `AnimatedBuilder` which only repaints the specific widget being translated, keeping the rest of the tree untouched.

---

## Project Structure

```
lib/
├── main.dart                  # App entry, MultiBlocProvider setup
├── blocs/
│   ├── story/                 # StoryBloc, StoryEvent, StoryState
│   └── quiz/                  # QuizBloc, QuizEvent, QuizState
├── models/
│   └── quiz_model.dart        # QuizModel.fromJson(), quizData, storyText
├── screens/
│   └── screen_story.dart      # Main screen, animations, layout
├── theme/
│   └── app_theme.dart         # AppColors, AppTheme
└── widgets/
    ├── pip_character.dart      # Custom-painted robot character
    ├── comic_card.dart         # Reusable comic-style card
    ├── quiz_option.dart        # Data-driven option tile
    └── shake_widget.dart       # Reusable shake animation wrapper
```

## Dependencies

```yaml
flutter_bloc: ^8.1.3    # State management
equatable: ^2.0.5       # Value equality for BLoC states
flutter_tts: ^3.8.5     # On-device text-to-speech
confetti: ^0.7.0        # Celebratory confetti animation
google_fonts: ^6.1.0    # Bangers + Nunito typefaces
```