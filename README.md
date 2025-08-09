<p align="center">
    <a href="https://pub.dev/packages/telephony" alt="Pub">
        <img src="https://img.shields.io/pub/v/telephony" /></a>
    <a href="https://github.com/shounakmulay/Telephony/releases" alt="Release">
        <img src="https://img.shields.io/github/v/release/shounakmulay/telephony" /></a>
    <a href="https://github.com/shounakmulay/Telephony/actions/workflows/Telephony_CI.yml?query=branch%3Adevelop" alt="Build">
        <img src="https://github.com/shounakmulay/telephony/actions/workflows/Telephony_CI.yml/badge.svg?branch=develop" /></a>
</p>


# Flutter Telephony Plugin

A Flutter plugin to use telephony features such as:
- Send SMS Messages
- Query SMS Messages  
- Listen for incoming SMS
- Retrieve various network parameters
- **NEW: Automatic message status management**

This plugin tries to replicate some of the functionality provided by Android's Telephony class.

## Features

### Core Features
- Send SMS Messages
- Query SMS Messages (Inbox, Sent, Draft)
- Listen for incoming SMS
- Retrieve network parameters
- Background message handling

### New Features - Message Status Management
- **Automatic status checking**: Automatically checks and updates expired message statuses
- **Status filtering**: Get messages by specific status (Pending, Complete, Failed)
- **Manual status updates**: Update message status manually
- **Expired message detection**: Automatically detects and updates messages that have exceeded their timeout period
- **Real-time monitoring**: Continuous monitoring of message statuses with configurable intervals

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  telephony: ^0.2.0
```

## Usage

### Basic Setup

```dart
import 'package:telephony/telephony.dart';

final telephony = Telephony.instance;

// Request permissions
final bool? result = await telephony.requestPhoneAndSmsPermissions;

if (result != null && result) {
  // Start listening for incoming SMS
  telephony.listenIncomingSms(
    onNewMessage: (SmsMessage message) {
      print('New message: ${message.body}');
    },
    onBackgroundMessage: onBackgroundMessage,
  );
}
```

### Message Status Management

#### Automatic Status Checking
The plugin now automatically checks message statuses every minute and updates expired messages:

```dart
// Start automatic status checking (enabled by default when listening to SMS)
telephony.listenIncomingSms(
  onNewMessage: onNewMessage,
  onBackgroundMessage: onBackgroundMessage,
);

// Manual control of status checking
telephony.startStatusCheck();  // Start status checking
telephony.stopStatusCheck();   // Stop status checking
```

#### Get Messages by Status
```dart
// Get pending messages
final pendingMessages = await telephony.getMessagesByStatus(SmsStatus.STATUS_PENDING);

// Get completed messages  
final completedMessages = await telephony.getMessagesByStatus(SmsStatus.STATUS_COMPLETE);

// Get failed messages
final failedMessages = await telephony.getMessagesByStatus(SmsStatus.STATUS_FAILED);
```

#### Manual Status Updates
```dart
// Update a specific message status
final success = await telephony.updateMessageStatus(
  messageId, 
  SmsStatus.STATUS_COMPLETE
);

if (success) {
  print('Message status updated successfully');
}
```

#### Check and Update Expired Messages
```dart
// Check for expired messages with default 5-minute timeout
final updatedCount = await telephony.checkAndUpdateExpiredMessages();

// Or specify custom timeout
final updatedCount = await telephony.checkAndUpdateExpiredMessages(
  timeout: Duration(minutes: 10)
);

print('Updated $updatedCount expired messages');
```

#### Resource Management
```dart
@override
void dispose() {
  telephony.dispose(); // Clean up resources
  super.dispose();
}
```

### Message Status Values

The plugin uses the following status values:
- `STATUS_PENDING` (32): Message is waiting to be processed
- `STATUS_COMPLETE` (0): Message has been processed successfully  
- `STATUS_FAILED` (64): Message processing failed
- `STATUS_NONE` (-1): No status information available

### Background Message Handling

```dart
// Top-level function for background message handling
@pragma('vm:entry-point')
void onBackgroundMessage(SmsMessage message) {
  print('Background message: ${message.body}');
}
```

## Permissions

Add the following permissions to your `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.SEND_SMS" />
<uses-permission android:name="android.permission.READ_SMS" />
<uses-permission android:name="android.permission.RECEIVE_SMS" />
<uses-permission android:name="android.permission.READ_PHONE_STATE" />
<uses-permission android:name="android.permission.CALL_PHONE" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

## Example App

The example app demonstrates:
- Basic SMS functionality
- Message status management
- Real-time status monitoring
- Manual status updates
- Expired message detection

Run the example:
```bash
cd example
flutter run
```

## How It Works

### Automatic Status Management
1. **Timer-based checking**: The plugin runs a timer every minute to check message statuses
2. **Expiration detection**: Messages are considered expired after 5 minutes (configurable)
3. **Automatic updates**: Expired messages are automatically updated to `STATUS_COMPLETE`
4. **Background processing**: Status checking continues even when the app is in the background

### Status Update Process
1. Query all messages with `STATUS_PENDING`
2. Check timestamp against current time
3. If timeout exceeded, update status to `STATUS_COMPLETE`
4. Notify Flutter app of changes

## Troubleshooting

### Common Issues

1. **Permission denied**: Ensure all required permissions are granted
2. **Status not updating**: Check if the device supports the required SMS operations
3. **Background processing stopped**: Verify the app has necessary background permissions

### Debug Information
Enable debug logging to see detailed status checking information:
```dart
// Check console for debug messages about status updates
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
