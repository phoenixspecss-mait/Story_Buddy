part of 'story_bloc.dart';

abstract class StoryState extends Equatable {
  const StoryState();
  @override
  List<Object?> get props => [];
}

// Initial — button visible, nothing playing
class StoryIdleState extends StoryState {
  const StoryIdleState();
}

// TTS initializing / buffering
class StoryLoadingState extends StoryState {
  const StoryLoadingState();
}

// TTS actively narrating
class StoryPlayingState extends StoryState {
  const StoryPlayingState();
}

// TTS done — triggers quiz reveal
class StoryFinishedState extends StoryState {
  const StoryFinishedState();
}

// TTS failed
class StoryErrorState extends StoryState {
  final String message;
  const StoryErrorState(this.message);
  @override
  List<Object?> get props => [message];
}