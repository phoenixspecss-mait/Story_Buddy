# Story Buddy — Peblo Flutter Challenge

## Framework Choice
Flutter + BLoC. Chosen for...

## Audio → Quiz Transition
StoryBloc emits `StoryFinishedState` via TTS `completionHandler`. 
A `BlocListener` in StoryScreen catches this, fires `RevealQuizEvent` 
on QuizBloc, and starts the `AnimationController` for fade+slide.

## Data-Driven Quiz
`QuizModel.fromJson()` deserializes the JSON. The UI uses 
`List.generate(quizData.options.length, ...)` so 3, 4, or 5 options 
render automatically with no code changes.

## Caching Approach
Device TTS needs no caching. For ElevenLabs/remote audio, I'd use 
`path_provider` + `flutter_cache_manager` to cache MP3 by story ID.

## Audio Loading & Failure States
StoryBloc: Idle → Loading → Playing → Finished/Error. 
TTS `errorHandler` fires `StoryAudioErrorEvent`. UI shows a 
retry button. `close()` calls `_tts.stop()` to prevent leaks.

## Performance Profiling
[Add DevTools screenshot here]
- Animations use `AnimationController` with Tween — no setState() 
  inside animation loops
- `CustomPaint` for background grid uses `shouldRepaint → false`
- BlocBuilder scoped tightly to only the widgets that need rebuilding

## Lightweight on Mid-Range Android
- No heavy image assets (all UI is CustomPaint / vector)
- `flutter_tts` uses on-device engine, zero network dependency
- Confetti uses `numberOfParticles: 30` — tuned for low-end devices

## AI Usage
Used AI to scaffold the BLoC boilerplate. Rejected its suggestion 
to use a global singleton for TTS — kept it inside StoryBloc for 
proper lifecycle management and testability.