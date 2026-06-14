part of 'quiz_bloc.dart';

abstract class QuizState extends Equatable {
  const QuizState();
  @override
  List<Object?> get props => [];
}

// Quiz not yet revealed
class QuizHiddenState extends QuizState {
  const QuizHiddenState();
}

// Quiz visible, waiting for answer
class QuizVisibleState extends QuizState {
  const QuizVisibleState();
}

// Wrong answer tapped — triggers shake
class QuizWrongState extends QuizState {
  final String selected;
  const QuizWrongState(this.selected);
  @override
  List<Object?> get props => [selected];
}

// Correct answer — triggers confetti
class QuizCorrectState extends QuizState {
  const QuizCorrectState();
}