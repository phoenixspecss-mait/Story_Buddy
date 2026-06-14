import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:confetti/confetti.dart';
import 'package:google_fonts/google_fonts.dart';

import '../blocs/story/story_bloc.dart';
import '../blocs/quiz/quiz_bloc.dart';
import '../models/quiz_model.dart';
import '../theme/app_theme.dart';
import '../widgets/pip_character.dart';
import '../widgets/comic_card.dart';
import '../widgets/quiz_option.dart';

class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen>
    with SingleTickerProviderStateMixin {
  late final ConfettiController _confetti;
  late final AnimationController _quizReveal;
  late final Animation<double> _quizFade;
  late final Animation<Offset> _quizSlide;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    _quizReveal = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _quizFade = CurvedAnimation(parent: _quizReveal, curve: Curves.easeOut);
    _quizSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _quizReveal, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _confetti.dispose();
    _quizReveal.dispose();
    super.dispose();
  }

  // Letter labels — works for 3, 4, 5 options dynamically
  static const _letters = ['A', 'B', 'C', 'D', 'E'];

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // When story finishes → reveal quiz
        BlocListener<StoryBloc, StoryState>(
          listener: (context, state) {
            if (state is StoryFinishedState) {
              context.read<QuizBloc>().add(const RevealQuizEvent());
              _quizReveal.forward();
            }
          },
        ),
        // When quiz correct → fire confetti
        BlocListener<QuizBloc, QuizState>(
          listener: (context, state) {
            if (state is QuizCorrectState) {
              _confetti.play();
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: Stack(
          children: [
            // Sketch grid background
            CustomPaint(
              size: MediaQuery.of(context).size,
              painter: _GridPainter(),
            ),

            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 20),
                    _buildBuddySection(),
                    const SizedBox(height: 20),
                    _buildStoryCard(),
                    const SizedBox(height: 16),
                    _buildReadButton(),
                    const SizedBox(height: 24),
                    _buildQuizSection(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Confetti burst from top center
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 30,
                colors: const [
                  AppColors.red,
                  AppColors.green,
                  Color(0xFFFFD93D),
                  AppColors.ink,
                ],
                emissionFrequency: 0.05,
                gravity: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'PEBLO',
          style: GoogleFonts.bangers(
            fontSize: 30,
            color: AppColors.ink,
            letterSpacing: 3,
          ),
        ),
        ComicCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          borderRadius: 8,
          child: Row(
            children: [
              const Text('⭐', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 4),
              Text(
                '320 pts',
                style: GoogleFonts.bangers(
                  fontSize: 16,
                  letterSpacing: 1,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBuddySection() {
    return BlocBuilder<StoryBloc, StoryState>(
      builder: (context, storyState) {
        return BlocBuilder<QuizBloc, QuizState>(
          builder: (context, quizState) {
            final isHappy = quizState is QuizCorrectState;
            final isPlaying = storyState is StoryPlayingState;

            return Center(
              child: Column(
                children: [
                  PipCharacter(
                    isHappy: isHappy,
                    isPlaying: isPlaying,
                    size: 110,
                  ),
                  const SizedBox(height: 8),
                  ComicCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    borderRadius: 20,
                    child: Text(
                      _getBuddyMessage(storyState, quizState),
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _getBuddyMessage(StoryState story, QuizState quiz) {
    if (quiz is QuizCorrectState) return "🎉 You're amazing!";
    if (quiz is QuizWrongState) return "Hmm, try again! 🤔";
    if (quiz is QuizVisibleState) return "Now answer the question! 🧠";
    if (story is StoryLoadingState) return "Getting ready... 🎵";
    if (story is StoryPlayingState) return "Listen carefully! 👂";
    if (story is StoryErrorState) return "Oops! Something went wrong 😅";
    return "Hi! I'm Pip. Tap to hear my story! 📖";
  }

  Widget _buildStoryCard() {
    return ComicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'STORY',
                  style: GoogleFonts.bangers(
                    fontSize: 11,
                    color: AppColors.cream,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Dashed line
              Expanded(
                child: CustomPaint(painter: _DashedLinePainter()),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            storyText,
            style: GoogleFonts.nunito(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadButton() {
    return BlocBuilder<StoryBloc, StoryState>(
      builder: (context, state) {
        if (state is StoryPlayingState) {
          return _ComicButton(
            label: '🔊  READING...',
            enabled: false,
            onTap: () {},
          );
        }
        if (state is StoryLoadingState) {
          return _ComicButton(
            label: '⏳  LOADING...',
            enabled: false,
            onTap: () {},
          );
        }
        if (state is StoryErrorState) {
          return Column(
            children: [
              ComicCard(
                background: const Color(0xFFFFF0F0),
                child: Row(
                  children: [
                    const Text('⚠️', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.message,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _ComicButton(
                label: '🔄  TRY AGAIN',
                onTap: () =>
                    context.read<StoryBloc>().add(const RetryStoryEvent()),
              ),
            ],
          );
        }
        if (state is StoryFinishedState) {
          return _ComicButton(
            label: '✅  STORY DONE!',
            enabled: false,
            onTap: () {},
          );
        }
        // Idle
        return _ComicButton(
          label: '🔊  READ ME A STORY!',
          onTap: () =>
              context.read<StoryBloc>().add(const PlayStoryEvent()),
        );
      },
    );
  }

  Widget _buildQuizSection() {
    return BlocBuilder<QuizBloc, QuizState>(
      builder: (context, state) {
        if (state is QuizHiddenState) return const SizedBox.shrink();

        return FadeTransition(
          opacity: _quizFade,
          child: SlideTransition(
            position: _quizSlide,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dashed divider
                Row(
                  children: [
                    Expanded(child: CustomPaint(painter: _DashedLinePainter())),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'QUIZ TIME',
                        style: GoogleFonts.bangers(
                          fontSize: 14,
                          color: AppColors.ink,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                    Expanded(child: CustomPaint(painter: _DashedLinePainter())),
                  ],
                ),
                const SizedBox(height: 14),

                ComicCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.ink,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Q',
                              style: GoogleFonts.bangers(
                                fontSize: 14,
                                color: AppColors.cream,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              quizData.question,
                              style: GoogleFonts.nunito(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Data-driven options — works for 3, 4, 5 options
                      ...List.generate(quizData.options.length, (i) {
                        final option = quizData.options[i];
                        final letter = _letters[i];

                        OptionState optionState = OptionState.idle;
                        if (state is QuizCorrectState &&
                            option == quizData.answer) {
                          optionState = OptionState.correct;
                        } else if (state is QuizWrongState &&
                            option == state.selected) {
                          optionState = OptionState.wrong;
                        }

                        return QuizOption(
                          label: option,
                          letter: letter,
                          optionState: optionState,
                          onTap: () => context
                              .read<QuizBloc>()
                              .add(AnswerSelectedEvent(option)),
                        );
                      }),
                    ],
                  ),
                ),

                // Success banner
                if (state is QuizCorrectState) ...[
                  const SizedBox(height: 16),
                  ComicCard(
                    background: const Color(0xFFEDF9F0),
                    child: Row(
                      children: [
                        const Text('🎉', style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AWESOME JOB!',
                              style: GoogleFonts.bangers(
                                fontSize: 20,
                                color: AppColors.green,
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              'You got it right! +10 stars ⭐',
                              style: GoogleFonts.nunito(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// Chunky comic-style button
class _ComicButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  const _ComicButton({
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: enabled ? AppColors.ink : AppColors.sketchGrey,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.ink, width: 2.5),
          boxShadow: enabled
              ? [
                  const BoxShadow(
                    color: AppColors.ink,
                    offset: Offset(4, 4),
                    blurRadius: 0,
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.bangers(
              fontSize: 20,
              color: AppColors.cream,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }
}

// Background sketch grid
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A1008).withOpacity(0.04)
      ..strokeWidth = 1;
    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}

// Dashed line painter
class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A1008).withOpacity(0.3)
      ..strokeWidth = 1.5;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, size.height / 2), Offset(x + 6, size.height / 2), paint);
      x += 12;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => false;
}