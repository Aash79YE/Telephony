# Changelog

## [0.2.0] - 2024-01-XX

### Added
- **Automatic Message Status Management**: New system to automatically check and update expired message statuses
- **Status Filtering**: New methods to get messages by specific status (Pending, Complete, Failed)
- **Manual Status Updates**: Ability to manually update message status for specific messages
- **Expired Message Detection**: Automatic detection and updating of messages that have exceeded their timeout period
- **Real-time Status Monitoring**: Continuous monitoring of message statuses with configurable intervals
- **Resource Management**: New `dispose()` method to properly clean up resources
- **Background Status Checking**: Status checking continues even when the app is in the background

### New Methods
- `startStatusCheck()`: Manually start status checking
- `stopStatusCheck()`: Manually stop status checking
- `updateMessageStatus(int messageId, SmsStatus newStatus)`: Update specific message status
- `getMessagesByStatus(SmsStatus status)`: Get messages by specific status
- `checkAndUpdateExpiredMessages({Duration timeout})`: Check and update expired messages
- `dispose()`: Clean up resources and stop timers

### Enhanced Features
- **Automatic Timer**: Status checking runs every minute by default (configurable)
- **Timeout Configuration**: Configurable timeout duration for message expiration (default: 5 minutes)
- **Error Handling**: Improved error handling and logging for status operations
- **Performance**: Optimized queries for status-based message filtering

### Android Native Updates
- New `UPDATE_MESSAGE_STATUS` action in SmsAction enum
- New `ActionType.UPDATE` for handling status update operations
- Enhanced SmsController with `updateMessageStatus()` method
- Improved permission handling for status update operations

### Example App Updates
- Complete UI overhaul with Arabic language support
- Real-time message status monitoring
- Tabbed interface for pending and completed messages
- Manual status update controls
- Status checking controls and feedback

### Breaking Changes
- None

### Migration Guide
- No migration required for existing code
- New features are opt-in and don't affect existing functionality
- Existing `listenIncomingSms()` calls automatically enable status checking

## [0.1.0] - Previous Release

### Features
- Basic SMS functionality
- Query SMS messages
- Listen for incoming SMS
- Network parameters retrieval
- Background message handling

## [0.0.9] - Previous Release

### Features
- Initial release
- Core telephony functionality
- Android platform support

