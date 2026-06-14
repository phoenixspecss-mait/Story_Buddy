import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/quiz_model.dart';

part 'quiz_event.dart';
part 'quiz_state.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  final QuizModel quiz;

  QuizBloc({required this.quiz}) : super(const QuizHiddenState()) {
    on<RevealQuizEvent>(_onReveal);
    on<AnswerSelectedEvent>(_onAnswerSelected);
    on<ResetQuizEvent>(_onReset);
  }

  void _onReveal(RevealQuizEvent event, Emitter<QuizState> emit) {
    emit(const QuizVisibleState());
  }

  void _onAnswerSelected(AnswerSelectedEvent event, Emitter<QuizState> emit) {
    if (state is QuizCorrectState) return; // already won, ignore taps
    if (event.selected == quiz.answer) {
      emit(const QuizCorrectState());
    } else {
      emit(QuizWrongState(event.selected));
      // Reset back to visible after shake so user can try again
      Future.delayed(const Duration(milliseconds: 700), () {
        if (!isClosed) add(const ResetQuizEvent());
      });
    }
  }

  void _onReset(ResetQuizEvent event, Emitter<QuizState> emit) {
    if (state is! QuizCorrectState) {
      emit(const QuizVisibleState());
    }
  }
}