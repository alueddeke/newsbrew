# NewsBrew Setup Guide 🚀

This guide will walk you through setting up NewsBrew on your Android device step by step.

## Prerequisites

Before you begin, make sure you have:

- ✅ Flutter SDK installed (we just installed this)
- ✅ Android Studio or VS Code with Flutter extension
- ✅ Android device or emulator
- ✅ Gmail account
- ✅ Basic understanding of command line

## Step 1: Project Setup ✅

We've already completed this step! The NewsBrew project is created and all dependencies are installed.

## Step 2: Gmail API Setup

### 2.1 Create Google Cloud Project

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Click "Select a project" → "New Project"
3. Name it "NewsBrew" and click "Create"

### 2.2 Enable Gmail API

1. In your project, go to "APIs & Services" → "Library"
2. Search for "Gmail API"
3. Click on it and press "Enable"

### 2.3 Create OAuth 2.0 Credentials

1. Go to "APIs & Services" → "Credentials"
2. Click "Create Credentials" → "OAuth 2.0 Client IDs"
3. Choose "Android" as application type
4. Fill in the details:
   - **Package name**: `com.example.newsbrew` (or your custom package)
   - **SHA-1 fingerprint**: We'll get this in the next step
5. Click "Create"

### 2.4 Get SHA-1 Fingerprint

Run this command in your terminal:

```bash
cd newsbrew
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Copy the SHA-1 value and add it to your OAuth credentials.

### 2.5 Update App Credentials

1. Open `lib/services/gmail_service.dart`
2. Replace the placeholder values:
   ```dart
   static const String _clientId = 'YOUR_ACTUAL_CLIENT_ID';
   static const String _clientSecret = 'YOUR_ACTUAL_CLIENT_SECRET';
   ```

## Step 3: Run the App

### 3.1 Connect Your Device

1. Enable Developer Options on your Android device:
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times
   - Go back to Settings → Developer Options
   - Enable "USB Debugging"

2. Connect your device via USB
3. Run `flutter devices` to verify connection

### 3.2 Launch the App

```bash
flutter run
```

The app should now install and launch on your device!

## Step 4: First Time Setup

### 4.1 App Permissions

When the app launches, grant these permissions:
- **Storage**: For saving summaries locally
- **Notifications**: For daily reminders
- **Internet**: For Gmail API access

### 4.2 Add Newsletter Emails

1. Tap the "Settings" tab (bottom right)
2. In "Newsletter Subscriptions", add email addresses like:
   - `dan@tldrnewsletter.com` (TLDR)
   - `newsletter@example.com` (your newsletters)
3. Tap "Add" for each

### 4.3 Gmail Authentication

1. Go back to "Home" tab
2. Tap the refresh button (top right)
3. The app will prompt for Gmail authentication
4. Follow the OAuth flow in your browser
5. Grant the requested permissions

### 4.4 Generate Your First Summary

1. After authentication, tap "Generate Summary"
2. The app will fetch and process your newsletters
3. You'll see a categorized summary appear!

## Step 5: Daily Usage

### 5.1 Morning Routine

1. **7 AM**: You'll get a notification that your summary is ready
2. **Open the app** and read/listen to your summary
3. **Tap categories** to expand and see details
4. **Tap article links** to read full stories

### 5.2 After Reading

1. Go to "Email Management" tab
2. Select the summary you just read
3. Tap "Delete All Emails from Gmail"
4. Confirm to move processed emails to trash

### 5.3 Customization

- **Theme**: Settings → Appearance → Choose Light/Dark/System
- **Notifications**: Settings → Notifications → Toggle on/off
- **Newsletters**: Settings → Add/remove email addresses

## Troubleshooting

### App Won't Launch

```bash
# Check Flutter installation
flutter doctor

# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

### Gmail Authentication Fails

1. **Check credentials**: Verify client ID/secret in `gmail_service.dart`
2. **Check package name**: Must match OAuth credentials
3. **Check SHA-1**: Must match OAuth credentials
4. **Check API**: Ensure Gmail API is enabled

### No Summaries Generated

1. **Check emails**: Verify newsletter addresses are added
2. **Check permissions**: Ensure Gmail access is granted
3. **Check internet**: Verify network connection
4. **Check logs**: Look for error messages in console

### Audio Not Working

1. **Check volume**: Ensure device volume is up
2. **Check permissions**: Grant audio permissions
3. **Restart app**: Close and reopen the app

## Next Steps

### For Development

1. **Study the code**: Explore the project structure
2. **Add features**: Implement AI summarization
3. **Test thoroughly**: Add unit and widget tests
4. **Deploy**: Build release APK for distribution

### For Production

1. **Add AI integration**: Connect to OpenAI or similar service
2. **Add error handling**: Improve error messages and recovery
3. **Add analytics**: Track usage and performance
4. **Add backup**: Implement cloud sync

## Support

If you encounter issues:

1. **Check this guide** for common solutions
2. **Review the README** for detailed documentation
3. **Check Flutter docs** for framework-specific issues
4. **Create an issue** in the project repository

---

**Happy brewing! ☕**

Your NewsBrew app is now ready to help you stay informed and organized with your daily newsletters. 