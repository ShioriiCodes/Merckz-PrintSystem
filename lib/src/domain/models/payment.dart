enum PaymentMethod {
  cash,
  gcash,
  bank,
}

class Payment {
  const Payment({
    required this.id,
    required this.amount,
    required this.method,
    required this.paidAt,
  });

  final String id;
  final double amount;
  final PaymentMethod method;
  final DateTime paidAt;

  String get methodLabel => switch (method) {
        PaymentMethod.cash => 'Cash',
        PaymentMethod.gcash => 'GCash',
        PaymentMethod.bank => 'Bank',
      };
}

