class QuestionModel {
  final String id;
  final String question;
  final List<String> options;
  final String correctAnswer;

  QuestionModel({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
  });

  factory QuestionModel.fromMap(Map<String, dynamic> map, String id) {
    return QuestionModel(
      id: id,
      question: map['question'] ?? '',
      // Pastikan konversi dari dynamic ke List<String> aman
      options: List<String>.from(map['options'] ?? []),
      correctAnswer: map['correctAnswer'] ?? '',
    );
  }
}
