part of 'story_bloc.dart';

abstract class StoryEvent extends Equatable {
  const StoryEvent();
  @override
  List<Object?> get props => [];
}

class PlayStoryEvent extends StoryEvent {
  const PlayStoryEvent();
}

class StoryAudioFinishedEvent extends StoryEvent {
  const StoryAudioFinishedEvent();
}

class StoryAudioErrorEvent extends StoryEvent {
  final String message;
  const StoryAudioErrorEvent(this.message);
  @override
  List<Object?> get props => [message];
}

class RetryStoryEvent extends StoryEvent {
  const RetryStoryEvent();
}