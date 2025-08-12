import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/summary.dart';
import '../models/newsletter.dart';

class AppProvider extends ChangeNotifier {
  List<Summary> _summaries = [];
  List<Newsletter> _newsletters = [];
  bool _isLoading = false;
  String? _error;
  DateTime? _lastSummaryDate;

  // Getters
  List<Summary> get summaries => _summaries;
  List<Newsletter> get newsletters => _newsletters;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime? get lastSummaryDate => _lastSummaryDate;

  // Check if we need a new summary today
  bool get needsNewSummary {
    if (_lastSummaryDate == null) return true;
    final now = DateTime.now();
    final lastDate = _lastSummaryDate!;
    return now.year != lastDate.year || 
           now.month != lastDate.month || 
           now.day != lastDate.day;
  }

  AppProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load newsletters
    final newsletterEmails = prefs.getStringList('newsletter_emails') ?? [];
    _newsletters = newsletterEmails.map((email) => Newsletter(email: email)).toList();
    
    // Load last summary date
    final lastDateString = prefs.getString('last_summary_date');
    if (lastDateString != null) {
      _lastSummaryDate = DateTime.parse(lastDateString);
    }
    
    notifyListeners();
  }

  Future<void> addNewsletter(String email) async {
    if (!_newsletters.any((n) => n.email == email)) {
      _newsletters.add(Newsletter(email: email));
      await _saveNewsletters();
      notifyListeners();
    }
  }

  Future<void> removeNewsletter(String email) async {
    _newsletters.removeWhere((n) => n.email == email);
    await _saveNewsletters();
    notifyListeners();
  }

  Future<void> _saveNewsletters() async {
    final prefs = await SharedPreferences.getInstance();
    final emails = _newsletters.map((n) => n.email).toList();
    await prefs.setStringList('newsletter_emails', emails);
  }

  Future<void> updateLastSummaryDate() async {
    _lastSummaryDate = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_summary_date', _lastSummaryDate!.toIso8601String());
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void addSummary(Summary summary) {
    _summaries.insert(0, summary); // Add to beginning
    // Keep only last 7 days of summaries
    if (_summaries.length > 7) {
      _summaries = _summaries.take(7).toList();
    }
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
} 