import 'package:flutter_test/flutter_test.dart';
import 'package:financial_record_app/services/sms_parser.dart';
import 'package:financial_record_app/models/transaction.dart';

void main() {
  test('Parses Debit Alert SMS correctly', () {
    String sms = 'Dear Customer, your acct XXXXXX has been debited with USD 500.00 on 05/01. Available Bal USD 1000.';
    FinanceTransaction? f = SMSParser.parseSMS('Bank', sms, DateTime.now());
    
    expect(f, isNotNull);
    expect(f!.type, 'expense');
    expect(f.amount, 500.0);
  });

  test('Parses Credit Alert SMS correctly', () {
    String sms = 'Acct XXXXXX credited with Ksh 2,500.00 on 06/15.';
    FinanceTransaction? f = SMSParser.parseSMS('MPESA', sms, DateTime.now());
    
    expect(f, isNotNull);
    expect(f!.type, 'income');
    expect(f.amount, 2500.0);
  });

  test('Parses Rs amount correctly', () {
    String sms = 'Amount Rs. 1,000.50 debited from Acct ending 1234 on 05-02-23.';
    FinanceTransaction? f = SMSParser.parseSMS('Bank', sms, DateTime.now());
    
    expect(f, isNotNull);
    expect(f!.type, 'expense');
    expect(f.amount, 1000.50);
  });
}
