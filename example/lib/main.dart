import 'package:flutter/material.dart';
import 'dart:async';
import 'package:telephony/telephony.dart';

onBackgroundMessage(SmsMessage message) {
  debugPrint("onBackgroundMessage called");
}

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _message = "";
  final telephony = Telephony.instance;
  List<SmsMessage> _pendingMessages = [];
  List<SmsMessage> _completedMessages = [];
  Timer? _statusCheckTimer;

  @override
  void initState() {
    super.initState();
    initPlatformState();
    _startStatusCheck();
  }

  @override
  void dispose() {
    _statusCheckTimer?.cancel();
    telephony.dispose();
    super.dispose();
  }

  void _startStatusCheck() {
    // فحص حالة الرسائل كل دقيقة
    _statusCheckTimer = Timer.periodic(Duration(minutes: 1), (timer) {
      _checkMessageStatus();
    });
  }

  Future<void> _checkMessageStatus() async {
    try {
      // فحص الرسائل المنتهية الصلاحية وتحديث حالتها
      final updatedCount = await telephony.checkAndUpdateExpiredMessages();
      if (updatedCount > 0) {
        debugPrint('تم تحديث $updatedCount رسالة منتهية الصلاحية');
        _loadMessages();
      }
    } catch (e) {
      debugPrint('خطأ في فحص حالة الرسائل: $e');
    }
  }

  Future<void> _loadMessages() async {
    try {
      final pending = await telephony.getMessagesByStatus(SmsStatus.STATUS_PENDING);
      final completed = await telephony.getMessagesByStatus(SmsStatus.STATUS_COMPLETE);
      
      setState(() {
        _pendingMessages = pending;
        _completedMessages = completed;
      });
    } catch (e) {
      debugPrint('خطأ في تحميل الرسائل: $e');
    }
  }

  onMessage(SmsMessage message) async {
    setState(() {
      _message = message.body ?? "Error reading message body.";
    });
    // إعادة تحميل الرسائل عند استلام رسالة جديدة
    _loadMessages();
  }

  onSendStatus(SendStatus status) {
    setState(() {
      _message = status == SendStatus.SENT ? "sent" : "delivered";
    });
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {
    // Platform messages may fail, so we use a try/catch PlatformException.
    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.

    final bool? result = await telephony.requestPhoneAndSmsPermissions;

    if (result != null && result) {
      telephony.listenIncomingSms(
          onNewMessage: onMessage, onBackgroundMessage: onBackgroundMessage);
      
      // تحميل الرسائل الموجودة
      _loadMessages();
    }

    if (!mounted) return;
  }

  Future<void> _updateMessageStatus(SmsMessage message, SmsStatus newStatus) async {
    try {
      final success = await telephony.updateMessageStatus(message.id!, newStatus);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم تحديث حالة الرسالة بنجاح')),
        );
        _loadMessages();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل في تحديث حالة الرسالة')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        home: Scaffold(
      appBar: AppBar(
        title: const Text('نظام إدارة الرسائل'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadMessages,
          ),
        ],
      ),
      body: Column(
        children: [
          // رسالة SMS الأخيرة
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Text("آخر رسالة SMS مستلمة:", style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text(_message.isEmpty ? "لا توجد رسائل" : _message),
              ],
            ),
          ),
          
          // أزرار التحكم
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () async {
                  await telephony.openDialer("123413453");
                },
                child: Text('فتح الهاتف'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final count = await telephony.checkAndUpdateExpiredMessages();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تم تحديث $count رسالة')),
                  );
                  _loadMessages();
                },
                child: Text('فحص الرسائل المنتهية'),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          // الرسائل المعلقة
          Expanded(
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    labelColor: Colors.blue,
                    tabs: [
                      Tab(text: 'رسائل معلقة (${_pendingMessages.length})'),
                      Tab(text: 'رسائل مكتملة (${_completedMessages.length})'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        // الرسائل المعلقة
                        ListView.builder(
                          itemCount: _pendingMessages.length,
                          itemBuilder: (context, index) {
                            final message = _pendingMessages[index];
                            return ListTile(
                              title: Text(message.address ?? 'غير معروف'),
                              subtitle: Text(message.body ?? ''),
                              trailing: ElevatedButton(
                                onPressed: () => _updateMessageStatus(message, SmsStatus.STATUS_COMPLETE),
                                child: Text('إكمال'),
                              ),
                            );
                          },
                        ),
                        // الرسائل المكتملة
                        ListView.builder(
                          itemCount: _completedMessages.length,
                          itemBuilder: (context, index) {
                            final message = _completedMessages[index];
                            return ListTile(
                              title: Text(message.address ?? 'غير معروف'),
                              subtitle: Text(message.body ?? ''),
                              trailing: Icon(Icons.check_circle, color: Colors.green),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ));
  }
}
