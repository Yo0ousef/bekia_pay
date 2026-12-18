import 'package:bekia_pay/core/services/database_service/database_client.dart';
import 'package:bekia_pay/core/services/payment_service/payment_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CashOnDeliveryPaymentService implements PaymentService {
  final DatabaseClient databaseClient;
  final SupabaseClient supabaseClient;

  const CashOnDeliveryPaymentService({
    required this.databaseClient,
    required this.supabaseClient,
  });

  @override
  Future<PaymentResult> pay(PaymentRequest request) async {
    if (request.method != PaymentMethod.cashOnDelivery) {
      throw UnsupportedError('Unsupported payment method: ${request.method}');
    }

    if (supabaseClient.auth.currentUser == null) {
      throw StateError('A signed-in user is required to subscribe.');
    }

    // The row is written by the definer function, not the client: it sets
    // user_id from auth.uid(), keeps the status at pending, and the trigger
    // fills started_at and expires_at when the subscription goes active.
    final inserted = await supabaseClient.rpc(
      'create_subscription',
      params: {'p_plan_id': request.planId},
    );

    String? id;
    if (inserted is Map) {
      id = inserted['id']?.toString();
    } else if (inserted is List && inserted.isNotEmpty) {
      final first = inserted.first;
      if (first is Map) {
        id = first['id']?.toString();
      } else {
        id = first?.toString();
      }
    } else {
      id = inserted?.toString();
    }

    if (id == null || id.isEmpty) {
      throw const FormatException('Subscription insert did not return an id.');
    }
    return PaymentResult(
      subscriptionId: id,
      status: 'pending',
      paymentReference: 'cash_on_delivery',
    );
  }
}
