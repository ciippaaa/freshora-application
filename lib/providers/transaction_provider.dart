
import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionService _service = TransactionService();

  List<TransactionModel> transactions = [];
  TransactionModel? selectedTransaction;

  bool isLoading = false;
  bool isDetailLoading = false;
  String? errorMessage;

  Future<void> loadTransactions() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      transactions = await _service.getTransactions();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<TransactionModel?> loadTransactionDetail(int id) async {
    isDetailLoading = true;
    errorMessage = null;
    selectedTransaction = null;
    notifyListeners();

    try {
      final result = await _service.getTransactionDetail(id);
      selectedTransaction = result;
      return result;
    } catch (e) {
      errorMessage = e.toString();
      return null;
    } finally {
      isDetailLoading = false;
      notifyListeners();
    }
  }

  Future<dynamic> createTransaction({
    required List<Map<String, dynamic>> items,
    required String recipientName,
    required String recipientPhone,
    required String shippingAddress,
    String? paymentMethod,
  }) async {
    try {
      final result = await _service.createTransaction(
        items: items,
        recipientName: recipientName,
        recipientPhone: recipientPhone,
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
      );

      errorMessage = null;
      return result;
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    }
  }

  Future<bool> updateTransactionStatus(
    int id,
    String status,
  ) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _service.updateTransactionStatus(id, status);

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      notifyListeners();
    }
  }

  void clearSelectedTransaction() {
    selectedTransaction = null;
    errorMessage = null;
    notifyListeners();
  }
}
