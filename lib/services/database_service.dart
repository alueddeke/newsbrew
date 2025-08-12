import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/summary.dart';
import '../models/newsletter.dart';

class DatabaseService {
  static Database? _database;

  static Future<void> initialize() async {
    if (_database != null) return;

    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'newsbrew.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  static Future<void> _createTables(Database db, int version) async {
    // Summaries table
    await db.execute('''
      CREATE TABLE summaries (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        audioPath TEXT,
        isAudioGenerated INTEGER DEFAULT 0,
        audioDuration INTEGER,
        processedEmailIds TEXT
      )
    ''');

    // Summary categories table
    await db.execute('''
      CREATE TABLE summary_categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        summaryId TEXT NOT NULL,
        name TEXT NOT NULL,
        FOREIGN KEY (summaryId) REFERENCES summaries (id) ON DELETE CASCADE
      )
    ''');

    // Summary items table
    await db.execute('''
      CREATE TABLE summary_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        categoryId INTEGER NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        sourceEmail TEXT NOT NULL,
        originalEmailId TEXT,
        articleUrl TEXT,
        estimatedReadTime INTEGER DEFAULT 1,
        FOREIGN KEY (categoryId) REFERENCES summary_categories (id) ON DELETE CASCADE
      )
    ''');

    // Newsletters table
    await db.execute('''
      CREATE TABLE newsletters (
        email TEXT PRIMARY KEY,
        name TEXT,
        preferences TEXT,
        rating REAL DEFAULT 0.0,
        addedDate TEXT NOT NULL,
        isActive INTEGER DEFAULT 1
      )
    ''');

    // Newsletter suggestions table
    await db.execute('''
      CREATE TABLE newsletter_suggestions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL,
        name TEXT NOT NULL,
        reason TEXT NOT NULL,
        topics TEXT,
        confidence REAL DEFAULT 0.0,
        suggestedDate TEXT NOT NULL,
        isAccepted INTEGER DEFAULT 0
      )
    ''');
  }

  // Summary operations
  static Future<void> saveSummary(Summary summary) async {
    final db = _database!;
    await db.transaction((txn) async {
      // Save summary
      await txn.insert('summaries', {
        'id': summary.id,
        'date': summary.date.toIso8601String(),
        'audioPath': summary.audioPath,
        'isAudioGenerated': summary.isAudioGenerated ? 1 : 0,
        'audioDuration': summary.audioDuration?.inSeconds,
        'processedEmailIds': summary.processedEmailIds.join(','),
      });

      // Save categories and items
      for (final category in summary.categories) {
        final categoryId = await txn.insert('summary_categories', {
          'summaryId': summary.id,
          'name': category.name,
        });

        for (final item in category.items) {
          await txn.insert('summary_items', {
            'categoryId': categoryId,
            'title': item.title,
            'content': item.content,
            'sourceEmail': item.sourceEmail,
            'originalEmailId': item.originalEmailId,
            'articleUrl': item.articleUrl,
            'estimatedReadTime': item.estimatedReadTime,
          });
        }
      }
    });
  }

  static Future<List<Summary>> getSummaries({int limit = 7}) async {
    final db = _database!;
    final summaries = await db.query(
      'summaries',
      orderBy: 'date DESC',
      limit: limit,
    );

    final List<Summary> result = [];
    for (final summaryData in summaries) {
      final categories = await _getCategoriesForSummary(summaryData['id'] as String);
      final processedEmailIds = (summaryData['processedEmailIds'] as String).split(',').where((e) => e.isNotEmpty).toList();
      
      result.add(Summary(
        id: summaryData['id'] as String,
        date: DateTime.parse(summaryData['date'] as String),
        categories: categories,
        audioPath: summaryData['audioPath'] as String? ?? '',
        processedEmailIds: processedEmailIds,
        isAudioGenerated: summaryData['isAudioGenerated'] == 1,
        audioDuration: summaryData['audioDuration'] != null 
            ? Duration(seconds: summaryData['audioDuration'] as int)
            : null,
      ));
    }

    return result;
  }

  static Future<List<SummaryCategory>> _getCategoriesForSummary(String summaryId) async {
    final db = _database!;
    final categories = await db.query(
      'summary_categories',
      where: 'summaryId = ?',
      whereArgs: [summaryId],
    );

    final List<SummaryCategory> result = [];
    for (final categoryData in categories) {
      final items = await _getItemsForCategory(categoryData['id'] as int);
      result.add(SummaryCategory(
        name: categoryData['name'] as String,
        items: items,
      ));
    }

    return result;
  }

  static Future<List<SummaryItem>> _getItemsForCategory(int categoryId) async {
    final db = _database!;
    final items = await db.query(
      'summary_items',
      where: 'categoryId = ?',
      whereArgs: [categoryId],
    );

    return items.map((item) => SummaryItem(
      title: item['title'] as String,
      content: item['content'] as String,
      sourceEmail: item['sourceEmail'] as String,
      originalEmailId: item['originalEmailId'] as String?,
      articleUrl: item['articleUrl'] as String?,
      estimatedReadTime: item['estimatedReadTime'] as int,
    )).toList();
  }

  static Future<void> deleteOldSummaries() async {
    final db = _database!;
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    await db.delete(
      'summaries',
      where: 'date < ?',
      whereArgs: [sevenDaysAgo.toIso8601String()],
    );
  }

  // Newsletter operations
  static Future<void> saveNewsletter(Newsletter newsletter) async {
    final db = _database!;
    await db.insert(
      'newsletters',
      {
        'email': newsletter.email,
        'name': newsletter.name,
        'preferences': newsletter.preferences.join(','),
        'rating': newsletter.rating,
        'addedDate': newsletter.addedDate.toIso8601String(),
        'isActive': newsletter.isActive ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Newsletter>> getNewsletters() async {
    final db = _database!;
    final newsletters = await db.query('newsletters');

    return newsletters.map((data) => Newsletter(
      email: data['email'] as String,
      name: data['name'] as String?,
      preferences: (data['preferences'] as String).split(',').where((e) => e.isNotEmpty).toList(),
      rating: data['rating'] as double,
      addedDate: DateTime.parse(data['addedDate'] as String),
      isActive: data['isActive'] == 1,
    )).toList();
  }

  static Future<void> deleteNewsletter(String email) async {
    final db = _database!;
    await db.delete(
      'newsletters',
      where: 'email = ?',
      whereArgs: [email],
    );
  }

  static Future<void> close() async {
    await _database?.close();
    _database = null;
  }
} 