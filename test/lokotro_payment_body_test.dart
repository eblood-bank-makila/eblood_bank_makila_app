import 'package:eblood_bank_mak_app/payments/business/service/LokotroPayCheckoutService.dart';
import 'package:eblood_bank_mak_app/payments/business/service/PaymentApi.dart';
import 'package:flutter_test/flutter_test.dart';

PaymentInitiateResult initiate({String? firstName = 'Awa', String? email = 'awa@example.com', String? phone = '+243810000000'}) =>
    PaymentInitiateResult.success(
      customerReference: 'EB-1',
      amountCents: 1250,
      currency: 'CDF',
      state: 'pending',
      appKey: 'session',
      isProduction: false,
      notifyUrlAbsolute: 'https://api.example.com/cb',
      firstName: firstName,
      lastName: firstName == null ? null : 'Mbuyi',
      phoneNumber: phone,
      email: email,
      merchantName: 'eblood',
    );

const v1Keys = ['payment_method', 'user_info', 'payment_method_info', 'first_name', 'last_name', 'email',
    'phone_number', 'mobile_money_phone_number', 'wallet_number', 'fee_covered_by', 'delivery_behaviour'];

void main() {
  test('mobile money: v2 body with the method, the payer and the typed number as prefill', () {
    final json = LokotroPayCheckoutService.paymentBody(initiate(),
            paymentMethod: 'mobile_money', phoneNumberOverride: '+243990000000', mobileMoneyPhoneNumber: '+243990000000')
        .toJson();
    expect(json['payment_methods'], ['mobile_money']);
    expect(json['payer'], {'first_name': 'Awa', 'last_name': 'Mbuyi', 'phone_number': '+243990000000', 'email': 'awa@example.com'});
    expect(json['prefill'], {'mobile_money': {'phone_number': '+243990000000'}});
    expect(json['amount'], '12.50');
    expect(json['currency'], 'cdf');
    expect(json['transactional_currency'], 'cdf');
    expect(json['customer_reference'], 'EB-1');
    for (final k in v1Keys) {
      expect(json.containsKey(k), isFalse, reason: k);
    }
  });

  test('card: no mobile money prefill, the account phone stays the payer phone', () {
    final json = LokotroPayCheckoutService.paymentBody(initiate(), paymentMethod: 'card', mobileMoneyPhoneNumber: '+243990000000')
        .toJson();
    expect(json['payment_methods'], ['card']);
    expect(json['payer']['phone_number'], '+243810000000');
    expect(json.containsKey('prefill'), isFalse);
    for (final k in v1Keys) {
      expect(json.containsKey(k), isFalse, reason: k);
    }
  });

  test('an account with nothing on file sends no payer: the checkout asks', () {
    final json = LokotroPayCheckoutService.paymentBody(initiate(firstName: null, email: null, phone: null), paymentMethod: 'card')
        .toJson();
    expect(json.containsKey('payer'), isFalse);
  });
}
