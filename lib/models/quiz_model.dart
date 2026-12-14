class QuizModel {
  final String id;
  final String courseName;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizModel({
    required this.id,
    this.courseName = '',
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      id: json['id']?.toString() ?? '',
      courseName: json['course_name'] as String? ?? '',
      question: json['question'] as String? ?? '',
      options: json['options'] != null
          ? List<String>.from(json['options'])
          : <String>[],
      correctIndex: (json['correct_index'] ?? json['correctIndex'] ?? 0) as int,
      explanation: json['explanation'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_name': courseName,
      'question': question,
      'options': options,
      'correct_index': correctIndex,
      'explanation': explanation,
    };
  }
}
