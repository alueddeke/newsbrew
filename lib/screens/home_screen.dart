import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../models/summary.dart';
import '../services/audio_service.dart';
import 'package:audioplayers/audioplayers.dart';
import '../widgets/summary_card.dart';
import '../widgets/audio_player_widget.dart';
import '../widgets/loading_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Summary? _currentSummary;
  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _loadTodaySummary();
    _setupAudioListeners();
  }

  void _setupAudioListeners() {
    AudioService.positionStream.listen((position) {
      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
      }
    });

    AudioService.durationStream.listen((duration) {
      if (mounted) {
        setState(() {
          _totalDuration = duration;
        });
      }
    });

    AudioService.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  Future<void> _loadTodaySummary() async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final summaries = appProvider.summaries;
    
    if (summaries.isNotEmpty) {
      final today = DateTime.now();
      final todaySummary = summaries.firstWhere(
        (summary) => summary.date.year == today.year &&
                     summary.date.month == today.month &&
                     summary.date.day == today.day,
        orElse: () => summaries.first,
      );
      
      setState(() {
        _currentSummary = todaySummary;
      });
    }
  }

  Future<void> _generateNewSummary() async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    
    if (appProvider.newsletters.isEmpty) {
      _showNoNewslettersDialog();
      return;
    }

    appProvider.setLoading(true);
    
    try {
      // TODO: Implement actual summary generation
      // This is a placeholder for now
      await Future.delayed(const Duration(seconds: 2));
      
      // Create a mock summary for demonstration
      final mockSummary = Summary(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: DateTime.now(),
        categories: [
          SummaryCategory(
            name: 'Tech Trends',
            items: [
              SummaryItem(
                title: 'AI Breakthrough in Natural Language Processing',
                content: 'Researchers have developed a new AI model that significantly improves language understanding and generation capabilities.',
                sourceEmail: 'tech@example.com',
                estimatedReadTime: 3,
              ),
            ],
          ),
          SummaryCategory(
            name: 'Investment News',
            items: [
              SummaryItem(
                title: 'Market Analysis: Tech Stocks Show Strong Performance',
                content: 'Technology stocks continue to outperform other sectors, with particular strength in AI and cloud computing companies.',
                sourceEmail: 'finance@example.com',
                estimatedReadTime: 2,
              ),
            ],
          ),
        ],
        processedEmailIds: ['email1', 'email2'],
      );

      appProvider.addSummary(mockSummary);
      appProvider.updateLastSummaryDate();
      
      setState(() {
        _currentSummary = mockSummary;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Daily summary generated successfully!')),
      );
    } catch (e) {
      appProvider.setError('Failed to generate summary: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      appProvider.setLoading(false);
    }
  }

  void _showNoNewslettersDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No Newsletters Added'),
        content: const Text(
          'Please add some newsletter email addresses in the Settings tab before generating a summary.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NewsBrew ☕'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _generateNewSummary,
            tooltip: 'Generate New Summary',
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          if (appProvider.isLoading) {
            return const LoadingWidget();
          }

          if (appProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appProvider.error!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      appProvider.clearError();
                      _generateNewSummary();
                    },
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          if (_currentSummary == null) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              _buildSummaryHeader(),
              if (_currentSummary!.isAudioGenerated) _buildAudioPlayer(),
              Expanded(
                child: _buildSummaryContent(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.coffee,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'No Summary Yet',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the refresh button to generate your first daily summary!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _generateNewSummary,
            icon: const Icon(Icons.refresh),
            label: const Text('Generate Summary'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Summary',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('EEEE, MMMM d, y').format(_currentSummary!.date),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioPlayer() {
    return AudioPlayerWidget(
      isPlaying: _isPlaying,
      currentPosition: _currentPosition,
      totalDuration: _totalDuration,
      onPlay: () => AudioService.playAudio(_currentSummary!.audioPath),
      onPause: AudioService.pauseAudio,
      onSeek: AudioService.seekTo,
    );
  }

  Widget _buildSummaryContent() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _currentSummary!.categories.length,
      itemBuilder: (context, index) {
        final category = _currentSummary!.categories[index];
        return SummaryCard(category: category);
      },
    );
  }
} 