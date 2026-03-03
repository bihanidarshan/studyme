class VideoModel {
  final String id;
  final String title;
  final String instructor;
  final String description;
  final String thumbnailUrl;
  final String videoUrl;
  final String category;
  final double rating;
  final int students;
  final int durationMinutes;
  final double price;
  final bool isFeatured;
  final List<String> tags;

  const VideoModel({
    required this.id,
    required this.title,
    required this.instructor,
    required this.description,
    required this.thumbnailUrl,
    required this.videoUrl,
    required this.category,
    required this.rating,
    required this.students,
    required this.durationMinutes,
    required this.price,
    this.isFeatured = false,
    this.tags = const [],
  });

  String get formattedDuration {
    if (durationMinutes < 60) return '${durationMinutes}m';
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    return m > 0 ? '${h}h ${m}m' : '${h}h';
  }

  String get formattedStudents {
    if (students >= 1000) return '${(students / 1000).toStringAsFixed(1)}k';
    return students.toString();
  }
}
