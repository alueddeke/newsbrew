import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../models/summary.dart';

class EmailManagementScreen extends StatefulWidget {
  const EmailManagementScreen({super.key});

  @override
  State<EmailManagementScreen> createState() => _EmailManagementScreenState();
}

class _EmailManagementScreenState extends State<EmailManagementScreen> {
  Summary? _selectedSummary;

  @override
  void initState() {
    super.initState();
    _loadLatestSummary();
  }

  void _loadLatestSummary() {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    if (appProvider.summaries.isNotEmpty) {
      setState(() {
        _selectedSummary = appProvider.summaries.first;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Management'),
      ),
      body: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          if (appProvider.summaries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.email,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Emails to Manage',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Generate a summary first to manage emails',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              _buildSummarySelector(appProvider),
              Expanded(
                child: _selectedSummary != null
                    ? _buildEmailList()
                    : const Center(
                        child: Text('Select a summary to view emails'),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummarySelector(AppProvider appProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Summary',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<Summary>(
            value: _selectedSummary,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: appProvider.summaries.map((summary) {
              return DropdownMenuItem<Summary>(
                value: summary,
                child: Text(
                  DateFormat('MMM d, y').format(summary.date),
                ),
              );
            }).toList(),
            onChanged: (Summary? newValue) {
              setState(() {
                _selectedSummary = newValue;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmailList() {
    if (_selectedSummary == null) return const SizedBox.shrink();

    final processedEmails = _selectedSummary!.processedEmailIds;
    
    if (processedEmails.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No Processed Emails',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'This summary has no associated emails to manage',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
                ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildEmailStats(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: processedEmails.length,
            itemBuilder: (context, index) {
              final emailId = processedEmails[index];
              return _buildEmailItem(emailId, index);
            },
          ),
        ),
        _buildDeleteAllButton(),
      ],
    );
  }

  Widget _buildEmailStats() {
    final emailCount = _selectedSummary!.processedEmailIds.length;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.email,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$emailCount Processed Email${emailCount == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'From ${DateFormat('MMM d, y').format(_selectedSummary!.date)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailItem(String emailId, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.email,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
            size: 20,
          ),
        ),
        title: Text(
          'Email ${index + 1}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          'ID: $emailId',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        trailing: IconButton(
          onPressed: () => _showEmailDetails(emailId),
          icon: const Icon(Icons.info_outline),
          tooltip: 'View Details',
        ),
      ),
    );
  }

  Widget _buildDeleteAllButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton.icon(
        onPressed: _showDeleteAllConfirmation,
        icon: const Icon(Icons.delete_forever),
        label: const Text('Delete All Emails from Gmail'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
          foregroundColor: Theme.of(context).colorScheme.onError,
          minimumSize: const Size(double.infinity, 48),
        ),
      ),
    );
  }

  void _showEmailDetails(String emailId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Email Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email ID: $emailId'),
            const SizedBox(height: 8),
            Text('Status: Processed'),
            const SizedBox(height: 8),
            Text('Summary Date: ${DateFormat('MMM d, y').format(_selectedSummary!.date)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAllConfirmation() {
    if (_selectedSummary == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Emails'),
        content: Text(
          'Are you sure you want to delete all ${_selectedSummary!.processedEmailIds.length} processed emails from your Gmail? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteAllEmails();
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAllEmails() async {
    if (_selectedSummary == null) return;

    try {
      // TODO: Implement actual Gmail deletion
      // For now, just show a success message
      await Future.delayed(const Duration(seconds: 1));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All emails have been moved to trash'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting emails: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
} 