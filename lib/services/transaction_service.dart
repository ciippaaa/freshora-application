
import 'api_client.dart';
import '../models/transaction_model.dart';

class TransactionService {
  final ApiClient _api = ApiClient.instance;

  Future<List<TransactionModel>> getTransactions() async {
    final response = await _api.get('/transactions');
    final rows = ApiClient.extractList(response);

    return rows.map(TransactionModel.fromJson).toList();
  }

  Future<TransactionModel> getTransactionDetail(int id) async {
    final response = await _api.get('/transactions/$id');
    final data = ApiClient.extractMap(response);

    if (data.isEmpty) {
      throw Exception('Detail pesanan tidak ditemukan.');
    }

    return TransactionModel.fromJson(data);
  }

  Future<dynamic> createTransaction({
    required List<Map<String, dynamic>> items,
    required String recipientName,
    required String recipientPhone,
    required String shippingAddress,
    String? paymentMethod,
  }) {
    return _api.post('/transactions', {
      'items': items,
      'recipient_name': recipientName,
      'recipient_phone': recipientPhone,
      'shipping_address': shippingAddress,
      'payment_method': paymentMethod,
    });
  }

  Future<dynamic> updateTransactionStatus(
    int id,
    String status,
  ) {
    return _api.patch('/transactions/$id/status', {
      'status': status,
    });
  }
}
