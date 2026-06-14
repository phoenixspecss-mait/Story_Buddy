class QuizModel {
  final String question;
  final List<String> options;
  final String answer;

  const QuizModel({
    required this.question,
    required this.options,
    required this.answer,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      question: json['question'] as String,
      options: List<String>.from(json['options'] as List),
      answer: json['answer'] as String,
    );
  }
}

// Simulates data coming from backend API
// Renderer handles any number of options dynamically
final quizData = QuizModel.fromJson({
  "question": "What colour was Pip the Robot's lost gear?",
  "options": ["Red", "Green", "Blue", "Yellow"],
  "answer": "Blue",
});

const storyText =
    "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...";