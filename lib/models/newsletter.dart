class Newsletter {
  final String email;
  final String? name;
  final List<String> preferences;
  final double rating; // User rating of this newsletter (0-5)
  final DateTime addedDate;
  final bool isActive;

  Newsletter({
    required this.email,
    this.name,
    this.preferences = const [],
    this.rating = 0.0,
    DateTime? addedDate,
    this.isActive = true,
  }) : addedDate = addedDate ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'name': name,
      'preferences': preferences,
      'rating': rating,
      'addedDate': addedDate.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory Newsletter.fromJson(Map<String, dynamic> json) {
    return Newsletter(
      email: json['email'],
      name: json['name'],
      preferences: List<String>.from(json['preferences'] ?? []),
      rating: json['rating']?.toDouble() ?? 0.0,
      addedDate: DateTime.parse(json['addedDate']),
      isActive: json['isActive'] ?? true,
    );
  }

  Newsletter copyWith({
    String? email,
    String? name,
    List<String>? preferences,
    double? rating,
    DateTime? addedDate,
    bool? isActive,
  }) {
    return Newsletter(
      email: email ?? this.email,
      name: name ?? this.name,
      preferences: preferences ?? this.preferences,
      rating: rating ?? this.rating,
      addedDate: addedDate ?? this.addedDate,
      isActive: isActive ?? this.isActive,
    );
  }
}

class NewsletterSuggestion {
  final String email;
  final String name;
  final String reason;
  final List<String> topics;
  final double confidence; // 0-1 confidence score

  NewsletterSuggestion({
    required this.email,
    required this.name,
    required this.reason,
    required this.topics,
    required this.confidence,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'name': name,
      'reason': reason,
      'topics': topics,
      'confidence': confidence,
    };
  }

  factory NewsletterSuggestion.fromJson(Map<String, dynamic> json) {
    return NewsletterSuggestion(
      email: json['email'],
      name: json['name'],
      reason: json['reason'],
      topics: List<String>.from(json['topics']),
      confidence: json['confidence']?.toDouble() ?? 0.0,
    );
  }
} 