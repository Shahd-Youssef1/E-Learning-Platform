class CourseModel {
  final int id;
  final String title;
  final String instructor;
  final String category;
  final double rating;
  final String level;
  final int hours;
  final int lessons;
  final int progress;
  final String description;

  const CourseModel({
    required this.id,
    required this.title,
    required this.instructor,
    required this.category,
    required this.rating,
    required this.level,
    required this.hours,
    required this.lessons,
    required this.progress,
    required this.description,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      instructor: json['instructor'] as String? ?? '',
      category: json['category'] as String? ?? 'Programming',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      level: json['level'] as String? ?? 'Beginner',
      hours: (json['hours'] as num?)?.toInt() ?? 20,
      lessons: (json['lessons'] as num?)?.toInt() ?? 24,
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'instructor': instructor,
      'category': category,
      'rating': rating,
      'level': level,
      'hours': hours,
      'lessons': lessons,
      'progress': progress,
      'description': description,
    };
  }

  CourseModel copyWith({
    int? id,
    String? title,
    String? instructor,
    String? category,
    double? rating,
    String? level,
    int? hours,
    int? lessons,
    int? progress,
    String? description,
  }) {
    return CourseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      instructor: instructor ?? this.instructor,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      level: level ?? this.level,
      hours: hours ?? this.hours,
      lessons: lessons ?? this.lessons,
      progress: progress ?? this.progress,
      description: description ?? this.description,
    );
  }
}
