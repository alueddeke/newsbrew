import 'package:googleapis/gmail/v1.dart' as gmail;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/summary.dart';

class GmailService {
  static gmail.GmailApi? _gmailApi;
  static AutoRefreshingAuthClient? _authClient;
  
  // You'll need to replace these with your actual Gmail API credentials
  static const String _clientId = 'YOUR_CLIENT_ID';
  static const String _clientSecret = 'YOUR_CLIENT_SECRET';
  static const List<String> _scopes = [
    gmail.GmailApi.gmailReadonlyScope,
    gmail.GmailApi.gmailModifyScope,
  ];

  static Future<bool> authenticate() async {
    try {
      final credentials = ClientId(_clientId, _clientSecret);

      _authClient = await clientViaUserConsent(
        credentials,
        _scopes,
        (url) async {
          // In a real app, you'd open this URL in a web browser
          // For now, we'll print it for manual authentication
          print('Please visit this URL to authenticate: $url');
        },
      );

      _gmailApi = gmail.GmailApi(_authClient!);
      return true;
    } catch (e) {
      print('Gmail authentication error: $e');
      return false;
    }
  }

  static Future<List<gmail.Message>> fetchNewsletterEmails(
    List<String> newsletterEmails,
    DateTime since,
  ) async {
    if (_gmailApi == null) {
      throw Exception('Gmail API not initialized. Please authenticate first.');
    }

    try {
      final query = _buildQuery(newsletterEmails, since);
      final response = await _gmailApi!.users.messages.list(
        'me',
        q: query,
        maxResults: 100,
      );

      if (response.messages == null) return [];

      final messages = <gmail.Message>[];
      for (final messageRef in response.messages!) {
        final message = await _gmailApi!.users.messages.get('me', messageRef.id!);
        if (message != null) {
          messages.add(message);
        }
      }

      return messages;
    } catch (e) {
      print('Error fetching emails: $e');
      return [];
    }
  }

  static String _buildQuery(List<String> emails, DateTime since) {
    final emailQuery = emails.map((email) => 'from:$email').join(' OR ');
    final dateQuery = 'after:${since.year}/${since.month}/${since.day}';
    return '($emailQuery) $dateQuery';
  }

  static Future<String> extractEmailContent(gmail.Message message) async {
    try {
      if (message.payload == null) return '';

      String content = '';
      
      if (message.payload!.body?.data != null) {
        content = _decodeBase64(message.payload!.body!.data!);
      } else if (message.payload!.parts != null) {
        for (final part in message.payload!.parts!) {
          if (part.mimeType == 'text/plain' && part.body?.data != null) {
            content = _decodeBase64(part.body!.data!);
            break;
          } else if (part.mimeType == 'text/html' && part.body?.data != null) {
            // For HTML content, we'd need to strip HTML tags
            content = _decodeBase64(part.body!.data!);
            content = _stripHtmlTags(content);
            break;
          }
        }
      }

      return content;
    } catch (e) {
      print('Error extracting email content: $e');
      return '';
    }
  }

  static String _decodeBase64(String data) {
    try {
      // Gmail uses URL-safe base64, so we need to convert it
      final normalized = data.replaceAll('-', '+').replaceAll('_', '/');
      final padded = normalized.padRight(normalized.length + (4 - normalized.length % 4) % 4, '=');
      final bytes = base64Decode(padded);
      return String.fromCharCodes(bytes);
    } catch (e) {
      print('Error decoding base64: $e');
      return '';
    }
  }

  static String _stripHtmlTags(String html) {
    // Simple HTML tag removal - in production, you'd use a proper HTML parser
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .trim();
  }

  static Future<void> moveEmailsToTrash(List<String> messageIds) async {
    if (_gmailApi == null) {
      throw Exception('Gmail API not initialized. Please authenticate first.');
    }

    try {
      for (final messageId in messageIds) {
        await _gmailApi!.users.messages.trash('me', messageId);
      }
    } catch (e) {
      print('Error moving emails to trash: $e');
      throw e;
    }
  }

  static Future<void> markEmailsAsRead(List<String> messageIds) async {
    if (_gmailApi == null) {
      throw Exception('Gmail API not initialized. Please authenticate first.');
    }

    try {
      for (final messageId in messageIds) {
        await _gmailApi!.users.messages.modify(
          gmail.ModifyMessageRequest(
            removeLabelIds: ['UNREAD'],
          ),
          'me',
          messageId,
        );
      }
    } catch (e) {
      print('Error marking emails as read: $e');
      rethrow;
    }
  }

  static Future<void> signOut() async {
    _authClient?.close();
    _authClient = null;
    _gmailApi = null;
  }

  static bool get isAuthenticated => _gmailApi != null;
} 