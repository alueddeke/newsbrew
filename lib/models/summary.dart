class Summary {
  final String id;
  final DateTime date;
  final List<SummaryCategory> categories;
  final String audioPath;
  final List<String> processedEmailIds;
  final bool isAudioGenerated;
  final Duration? audioDuration;

  Summary({
    required this.id,
    required this.date,
    required this.categories,
    this.audioPath = '',
    required this.processedEmailIds,
    this.isAudioGenerated = false,
    this.audioDuration,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'categories': categories.map((c) => c.toJson()).toList(),
      'audioPath': audioPath,
      'processedEmailIds': processedEmailIds,
      'isAudioGenerated': isAudioGenerated,
      'audioDuration': audioDuration?.inSeconds,
    };
  }

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      id: json['id'],
      date: DateTime.parse(json['date']),
      categories: (json['categories'] as List)
          .map((c) => SummaryCategory.fromJson(c))
          .toList(),
      audioPath: json['audioPath'] ?? '',
      processedEmailIds: List<String>.from(json['processedEmailIds']),
      isAudioGenerated: json['isAudioGenerated'] ?? false,
      audioDuration: json['audioDuration'] != null 
          ? Duration(seconds: json['audioDuration'])
          : null,
    );
  }
}

class SummaryCategory {
  final String name;
  final List<SummaryItem> items;

  SummaryCategory({
    required this.name,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  factory SummaryCategory.fromJson(Map<String, dynamic> json) {
    return SummaryCategory(
      name: json['name'],
      items: (json['items'] as List)
          .map((item) => SummaryItem.fromJson(item))
          .toList(),
    );
  }
}

class SummaryItem {
  final String title;
  final String content;
  final String sourceEmail;
  final String? originalEmailId;
  final String? articleUrl;
  final int estimatedReadTime; // in minutes

  SummaryItem({
    required this.title,
    required this.content,
    required this.sourceEmail,
    this.originalEmailId,
    this.articleUrl,
    this.estimatedReadTime = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'sourceEmail': sourceEmail,
      'originalEmailId': originalEmailId,
      'articleUrl': articleUrl,
      'estimatedReadTime': estimatedReadTime,
    };
  }

  factory SummaryItem.fromJson(Map<String, dynamic> json) {
    return SummaryItem(
      title: json['title'],
      content: json['content'],
      sourceEmail: json['sourceEmail'],
      originalEmailId: json['originalEmailId'],
      articleUrl: json['articleUrl'],
      estimatedReadTime: json['estimatedReadTime'] ?? 1,
    );
  }
} 