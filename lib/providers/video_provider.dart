import 'package:flutter/material.dart';
import '../models/video_model.dart';

class VideoProvider extends ChangeNotifier {
  final List<VideoModel> _videos = [
    VideoModel(
      id: '1',
      title: 'Flutter & Dart - Complete Developer Guide 2024',
      instructor: 'Andrea Bizzotto',
      description: 'Master Flutter and Dart from scratch. Build beautiful, natively compiled applications for mobile, web, and desktop from a single codebase.',
      thumbnailUrl: 'https://images.unsplash.com/photo-1551650975-87deedd944c3?w=800',
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      category: 'Development',
      rating: 4.8,
      students: 45200,
      durationMinutes: 420,
      price: 0,
      isFeatured: true,
      tags: ['Flutter', 'Dart', 'Mobile'],
    ),
    VideoModel(
      id: '2',
      title: 'UI/UX Design Masterclass: Figma to Flutter',
      instructor: 'Sarah Chen',
      description: 'Learn professional UI/UX design principles and implement them in Flutter. Create stunning interfaces that users love.',
      thumbnailUrl: 'https://images.unsplash.com/photo-1561070791-2526d30994b5?w=800',
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
      category: 'Design',
      rating: 4.9,
      students: 28100,
      durationMinutes: 360,
      price: 29.99,
      isFeatured: true,
      tags: ['Design', 'Figma', 'UI/UX'],
    ),
    VideoModel(
      id: '3',
      title: 'Machine Learning with Python: Zero to Hero',
      instructor: 'Dr. Raj Patel',
      description: 'Comprehensive ML course covering neural networks, deep learning, NLP, and computer vision with hands-on projects.',
      thumbnailUrl: 'https://images.unsplash.com/photo-1677442135968-6db3b0025e95?w=800',
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
      category: 'Data Science',
      rating: 4.7,
      students: 62300,
      durationMinutes: 580,
      price: 49.99,
      tags: ['Python', 'ML', 'AI'],
    ),
    VideoModel(
      id: '4',
      title: 'React Native: Build Cross-Platform Apps',
      instructor: 'Marcus Johnson',
      description: 'Build native mobile applications using React Native. Deploy to both iOS and Android from one codebase.',
      thumbnailUrl: 'https://images.unsplash.com/photo-1633356122102-3fe601e05bd2?w=800',
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
      category: 'Development',
      rating: 4.6,
      students: 38500,
      durationMinutes: 300,
      price: 39.99,
      tags: ['React', 'Mobile', 'JavaScript'],
    ),
    VideoModel(
      id: '5',
      title: 'Cybersecurity Fundamentals & Ethical Hacking',
      instructor: 'Lisa Thompson',
      description: 'Learn cybersecurity from the ground up. Understand attacks, defenses, and ethical hacking techniques used by professionals.',
      thumbnailUrl: 'https://images.unsplash.com/photo-1563986768494-4dee2763ff3f?w=800',
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
      category: 'Security',
      rating: 4.8,
      students: 19800,
      durationMinutes: 480,
      price: 59.99,
      isFeatured: true,
      tags: ['Security', 'Hacking', 'Networking'],
    ),
    VideoModel(
      id: '6',
      title: 'AWS Solutions Architect Certification',
      instructor: 'David Park',
      description: 'Prepare for the AWS Solutions Architect certification exam with comprehensive coverage of all AWS services.',
      thumbnailUrl: 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=800',
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
      category: 'Cloud',
      rating: 4.9,
      students: 51200,
      durationMinutes: 520,
      price: 44.99,
      tags: ['AWS', 'Cloud', 'DevOps'],
    ),
    VideoModel(
      id: '7',
      title: 'Digital Photography: Composition & Editing',
      instructor: 'Emma Rodriguez',
      description: 'Master photography from understanding your camera to advanced post-processing techniques in Lightroom and Photoshop.',
      thumbnailUrl: 'https://images.unsplash.com/photo-1492691527719-9d1e07e534b4?w=800',
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerMeltdowns.mp4',
      category: 'Photography',
      rating: 4.7,
      students: 15600,
      durationMinutes: 240,
      price: 24.99,
      tags: ['Photography', 'Lightroom', 'Creative'],
    ),
    VideoModel(
      id: '8',
      title: 'Node.js & Express: Backend Development',
      instructor: 'Alex Kumar',
      description: 'Build scalable backend applications with Node.js, Express, MongoDB, and REST APIs. Includes authentication and deployment.',
      thumbnailUrl: 'https://images.unsplash.com/photo-1627398242454-45a1465c2479?w=800',
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/SubaruOutbackOnStreetAndDirt.mp4',
      category: 'Development',
      rating: 4.6,
      students: 33400,
      durationMinutes: 380,
      price: 34.99,
      tags: ['Node.js', 'Backend', 'MongoDB'],
    ),
  ];

  List<VideoModel> get videos => _videos;
  
  List<VideoModel> get featuredVideos => _videos.where((v) => v.isFeatured).toList();
  
  List<VideoModel> getByCategory(String category) =>
      _videos.where((v) => v.category == category).toList();

  List<String> get categories => _videos.map((v) => v.category).toSet().toList();

  List<VideoModel> search(String query) {
    if (query.isEmpty) return _videos;
    final q = query.toLowerCase();
    return _videos.where((v) =>
      v.title.toLowerCase().contains(q) ||
      v.instructor.toLowerCase().contains(q) ||
      v.category.toLowerCase().contains(q) ||
      v.tags.any((t) => t.toLowerCase().contains(q))
    ).toList();
  }
}
