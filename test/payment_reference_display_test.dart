import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A payment is shown by eBlood's own reference (customer_reference). The
/// gateway transaction id is a token: it goes to the API, never on a screen.
void main() {
  test('the tracking page shows the payment reference, not the transaction id', () {
    final src = File('lib/blood_search_flow/ui/pages/live_tracking_page.dart').readAsStringSync();
    expect(src.contains('paymentResult?.transactionId'), isFalse);
    expect(src.contains("value: state.paymentResult?.requestIdentifier ?? '--'"), isTrue);
  });

  test('the payment success page gets the customer reference as its reference', () {
    final src = File('lib/orders/ui/pages/checkout/pages/PaymentStatusPage.dart').readAsStringSync();
    expect(src.contains('successRef = systemIdentifier;'), isTrue);
    expect(RegExp(r"successRef\s*=\s*data\['gateway_transaction_id'\]").hasMatch(src), isFalse);
  });
}
