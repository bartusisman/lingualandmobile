class QuizPracticeQuestion {
  final int questionIndex;
  final String imageUrl;
  final String question;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctOption;
  final String moduleName;

  QuizPracticeQuestion({
    required this.questionIndex,
    required this.question,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctOption,
    this.imageUrl = "",
    this.moduleName = "",
  });

  factory QuizPracticeQuestion.fromJson(Map<String, dynamic> json) {
    final List options = json['options'];
    return QuizPracticeQuestion(
      questionIndex: json['index'] as int,
      imageUrl: json['question_image'] ?? "",
      question: json['question'] as String,
      optionA: options[0] as String,
      optionB: options[1] as String,
      optionC: options[2] as String,
      optionD: options[3] as String,
      correctOption: json['correct_option'] as String,
      moduleName: json['module'] as String,
    );
  }
}
