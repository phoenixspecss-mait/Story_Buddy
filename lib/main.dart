import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/story/story_bloc.dart';
import 'blocs/quiz/quiz_bloc.dart';
import 'models/quiz_model.dart';
import 'screens/screen_story.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const StoryBuddyApp());
}

class StoryBuddyApp extends StatelessWidget {
  const StoryBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Peblo Story Buddy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => StoryBloc()),
          BlocProvider(
            create: (_) => QuizBloc(quiz: quizData),
          ),
        ],
        child: const StoryScreen(),
      ),
    );
  }
}
