part of 'quiz_bloc.dart';

abstract class QuizEvent extends Equatable {
  const QuizEvent();
  @override
  List<Object?> get props => [];
}

class RevealQuizEvent extends QuizEvent {
  const RevealQuizEvent();
}

class AnswerSelectedEvent extends QuizEvent {
  final String selected;
  const AnswerSelectedEvent(this.selected);
  @override
  List<Object?> get props => [selected];
}

class ResetQuizEvent extends QuizEvent {
  const ResetQuizEvent();
}