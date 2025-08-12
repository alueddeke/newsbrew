# NewsBrew ☕

**Your daily newsletter summary with AI-powered insights and audio playback.**

NewsBrew is a Flutter mobile app that helps you manage and summarize your daily newsletters. It connects to your Gmail account, fetches newsletters from specified email addresses, and provides you with categorized summaries that you can read or listen to.

## Features

### 📧 **Email Management**
- Connect to Gmail using OAuth2 authentication
- Add newsletter email addresses to track
- Automatically fetch and process daily newsletters
- Move processed emails to trash after reading

### 📝 **Smart Summaries**
- AI-powered content summarization
- Categorized summaries (Tech Trends, Investment News, etc.)
- Estimated read times for each article
- Source tracking for all content

### 🔊 **Audio Experience**
- Text-to-speech conversion of summaries
- Audio playback controls (play, pause, seek)
- Resume playback from where you left off
- Background audio support

### 🎨 **Beautiful UI**
- Material Design 3 with dark/light theme support
- Smooth animations and transitions
- Intuitive navigation with bottom tabs
- Responsive design for all screen sizes

### 🔔 **Smart Notifications**
- Daily summary notifications at 7 AM
- Weekly AI newsletter suggestions
- Customizable notification preferences

### 📊 **History & Management**
- View past summaries (7-day retention)
- Email management interface
- Delete processed emails from Gmail
- Summary history with audio playback

## Getting Started

### Prerequisites

- Flutter SDK (3.8.1 or higher)
- Android Studio / VS Code
- Android device or emulator
- Gmail account

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd newsbrew
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up Gmail API credentials**
   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Create a new project or select existing one
   - Enable Gmail API
   - Create OAuth 2.0 credentials
   - Download the credentials JSON file
   - Update `lib/services/gmail_service.dart` with your credentials

4. **Run the app**
   ```bash
   flutter run
   ```

### Gmail API Setup

1. **Enable Gmail API**
   - Visit [Google Cloud Console](https://console.cloud.google.com/)
   - Select your project
   - Go to "APIs & Services" > "Library"
   - Search for "Gmail API" and enable it

2. **Create OAuth 2.0 credentials**
   - Go to "APIs & Services" > "Credentials"
   - Click "Create Credentials" > "OAuth 2.0 Client IDs"
   - Choose "Android" as application type
   - Add your package name and SHA-1 fingerprint
   - Download the JSON file

3. **Update the app**
   - Replace `YOUR_CLIENT_ID` and `YOUR_CLIENT_SECRET` in `lib/services/gmail_service.dart`
   - Add your package name to the OAuth consent screen

## Usage

### First Time Setup

1. **Launch the app** and grant necessary permissions
2. **Go to Settings** and add newsletter email addresses
3. **Authenticate with Gmail** when prompted
4. **Generate your first summary** from the Home screen

### Daily Workflow

1. **Receive notification** at 7 AM (or manually generate)
2. **Read or listen** to your daily summary
3. **Explore categories** by tapping on them
4. **Open original articles** by tapping the link icon
5. **Delete processed emails** when finished

### Managing Newsletters

- **Add newsletters**: Settings > Newsletter Subscriptions
- **Remove newsletters**: Swipe left on newsletter in settings
- **View history**: History tab shows past summaries
- **Manage emails**: Email Management tab for Gmail operations

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── summary.dart         # Summary and category models
│   └── newsletter.dart      # Newsletter and suggestion models
├── providers/               # State management
│   ├── app_provider.dart    # Main app state
│   └── theme_provider.dart  # Theme management
├── screens/                 # UI screens
│   ├── home_screen.dart     # Main summary view
│   ├── history_screen.dart  # Past summaries
│   ├── settings_screen.dart # App settings
│   └── email_management_screen.dart # Email operations
├── services/                # Business logic
│   ├── audio_service.dart   # Audio playback
│   ├── database_service.dart # Local storage
│   ├── gmail_service.dart   # Gmail API integration
│   └── notification_service.dart # Local notifications
└── widgets/                 # Reusable UI components
    ├── audio_player_widget.dart
    ├── loading_widget.dart
    ├── newsletter_list_tile.dart
    └── summary_card.dart
```

## Dependencies

- **googleapis**: Gmail API integration
- **audioplayers**: Audio playback functionality
- **sqflite**: Local database storage
- **provider**: State management
- **flutter_local_notifications**: Local notifications
- **url_launcher**: Open external links
- **intl**: Date and time formatting
- **shimmer**: Loading animations

## Configuration

### Environment Variables

Create a `.env` file in the project root:

```env
GMAIL_CLIENT_ID=your_client_id
GMAIL_CLIENT_SECRET=your_client_secret
OPENAI_API_KEY=your_openai_key  # For AI summarization
```

### App Settings

- **Theme**: Light, Dark, or System
- **Notifications**: Daily summary and weekly suggestions
- **Storage**: 7-day summary retention
- **Audio**: Text-to-speech preferences

## Development

### Building for Production

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS (requires macOS)
flutter build ios --release
```

### Testing

```bash
# Run tests
flutter test

# Run with coverage
flutter test --coverage
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## Roadmap

### Version 1.1
- [ ] AI-powered newsletter suggestions
- [ ] Custom summary preferences
- [ ] Export summaries to PDF
- [ ] Multiple Gmail account support

### Version 1.2
- [ ] Offline mode
- [ ] Cloud backup
- [ ] Advanced filtering
- [ ] Newsletter analytics

### Version 1.3
- [ ] Web dashboard
- [ ] Team collaboration
- [ ] API for third-party integrations
- [ ] Advanced AI features

## Troubleshooting

### Common Issues

1. **Gmail authentication fails**
   - Check your OAuth credentials
   - Verify package name matches
   - Ensure Gmail API is enabled

2. **Audio not playing**
   - Check device volume
   - Grant audio permissions
   - Restart the app

3. **Summaries not generating**
   - Verify newsletter emails are added
   - Check internet connection
   - Ensure Gmail permissions

### Support

For issues and questions:
- Create an issue on GitHub
- Check the troubleshooting guide
- Review the documentation

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Flutter team for the amazing framework
- Google for Gmail API
- All contributors and beta testers

---

**Made with ☕ and ❤️ for newsletter lovers everywhere.**
