import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_tts/flutter_tts.dart';

part 'story_event.dart';
part 'story_state.dart';

class StoryBloc extends Bloc<StoryEvent, StoryState> {
  final FlutterTts _tts = FlutterTts();
  bool _ttsInitialized = false;

  StoryBloc() : super(const StoryIdleState()) {
    on<PlayStoryEvent>(_onPlay);
    on<StoryAudioFinishedEvent>(_onFinished);
    on<StoryAudioErrorEvent>(_onError);
    on<RetryStoryEvent>(_onRetry);
  }

  Future<void> _initTts() async {
    if (_ttsInitialized) return;
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.42); // slower for kids
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.1); // slightly higher pitch, friendlier

    _tts.setCompletionHandler(() {
      add(const StoryAudioFinishedEvent());
    });

    _tts.setErrorHandler((msg) {
      add(StoryAudioErrorEvent(msg.toString()));
    });

    _ttsInitialized = true;
  }

  Future<void> _onPlay(PlayStoryEvent event, Emitter<StoryState> emit) async {
    emit(const StoryLoadingState());
    try {
      await _initTts();
      emit(const StoryPlayingState());
      await _tts.speak(
        "Once upon a time, a clever little robot named Pip "
        "lost his shiny blue gear in the Whispering Woods...",
      );
    } catch (e) {
      emit(StoryErrorState("Oops! Couldn't start the story. Tap to retry!"));
    }
  }

  void _onFinished(StoryAudioFinishedEvent event, Emitter<StoryState> emit) {
    emit(const StoryFinishedState());
  }

  void _onError(StoryAudioErrorEvent event, Emitter<StoryState> emit) {
    emit(StoryErrorState("Oops! ${event.message}. Tap to retry!"));
  }

  Future<void> _onRetry(RetryStoryEvent event, Emitter<StoryState> emit) async {
    await _tts.stop();
    add(const PlayStoryEvent());
  }

  @override
  Future<void> close() async {
    await _tts.stop();
    return super.close();
  }
}