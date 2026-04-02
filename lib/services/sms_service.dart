import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';

class SMSService {
  final SmsQuery query = SmsQuery();

  Future<bool> requestSMSPermission() async {
    var status = await Permission.sms.status;
    if (status.isDenied) {
      status = await Permission.sms.request();
    }
    return status.isGranted;
  }

  Future<List<SmsMessage>> getMessages() async {
    bool hasPermission = await requestSMSPermission();
    if (hasPermission) {
      // Get all SMS. In a real app we might filter by specific senders or limit count.
      final messages = await query.querySms(
        kinds: [SmsQueryKind.inbox],
        count: 500, // Read last 500 for parsing
      );
      return messages;
    }
    return [];
  }
}
