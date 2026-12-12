import 'package:cloud_firestore/cloud_firestore.dart';

class Subscription {
  final String plan;
  final String status;
  final DateTime? startedAt;
  final DateTime? expiresAt;

  const Subscription({
    required this.plan,
    required this.status,
    this.startedAt,
    this.expiresAt,
  });

  factory Subscription.free() {
    return const Subscription(plan: 'free', status: 'active');
  }

  factory Subscription.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    if (data == null) {
      return Subscription.free();
    }

    final started = data['startedAt'];
    final expires = data['expiresAt'];

    return Subscription(
      plan: data['plan'] as String? ?? 'free',
      status: data['status'] as String? ?? 'inactive',
      startedAt: started is Timestamp ? started.toDate() : null,
      expiresAt: expires is Timestamp ? expires.toDate() : null,
    );
  }

  bool get isPremium =>
      plan == 'premium' &&
      status == 'active' &&
      expiresAt != null &&
      expiresAt!.isAfter(DateTime.now());

  bool get isExpired =>
      plan == 'premium' &&
      expiresAt != null &&
      !expiresAt!.isAfter(DateTime.now());

  String get effectivePlan => isPremium ? 'premium' : 'free';

  int get seniorLimit => isPremium ? 10 : 1;

  int get familyLimit => isPremium ? 5 : 1;

  static const int monthlyPrice = 99;
}
