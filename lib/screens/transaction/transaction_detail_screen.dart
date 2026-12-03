
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';

class TransactionDetailScreen extends StatefulWidget {
  final int transactionId;

  const TransactionDetailScreen({
    super.key,
    required this.transactionId,
  });

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState
    extends State<TransactionDetailScreen> {
  late Future<TransactionModel?> detailFuture;

  @override
  void initState() {
    super.initState();
    detailFuture = context
        .read<TransactionProvider>()
        .loadTransactionDetail(widget.transactionId);
  }

  String rupiah(double value) {
    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  String statusLabel(String status) {
    switch (status) {
      case 'completed':
        return 'Pesanan Selesai';
      case 'cancelled':
        return 'Pesanan Dibatalkan';
      default:
        return 'Menunggu Diproses';
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F3),
      appBar: AppBar(
        title: const Text(
          'Detail Pesanan',
          style: TextStyle(
            color: Color(0xFF344D38),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFFFF9F3),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xFF344D38),
        ),
      ),
      body: FutureBuilder<TransactionModel?>(
        future: detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFE97835),
              ),
            );
          }

          final transaction = snapshot.data;

          if (transaction == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.redAccent,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context
                              .read<TransactionProvider>()
                              .errorMessage ??
                          'Detail pesanan gagal dimuat.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          detailFuture = context
                              .read<TransactionProvider>()
                              .loadTransactionDetail(widget.transactionId);
                        });
                      },
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final color = statusColor(transaction.status);

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status Pesanan',
                      style: TextStyle(
                        color: Color(0xFF78866B),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: color,
                          size: 25,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            statusLabel(transaction.status),
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 30),
                    _infoRow(
                      'Nomor Pesanan',
                      '#${transaction.id}',
                    ),
                    const SizedBox(height: 13),
                    _infoRow(
                      'Tanggal',
                      transaction.transactionDate
                              ?.toLocal()
                              .toString()
                              .split('.')
                              .first ??
                          '-',
                    ),
                    const SizedBox(height: 13),
                    _infoRow(
                      'Metode Pembayaran',
                      transaction.paymentMethod,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rincian Produk',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: Color(0xFF344D38),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ...transaction.details.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Row(
                          children: [
                            Container(
                              width: 45,
                              height: 45,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFE9D9),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.shopping_basket_outlined,
                                color: Color(0xFFE97835),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF344D38),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${item.quantity} ${item.unit} × ${rupiah(item.price)}',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              rupiah(item.subtotal),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF344D38),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          rupiah(transaction.totalAmount),
                          style: const TextStyle(
                            color: Color(0xFFE97835),
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF78866B),
          ),
        ),
        const SizedBox(width: 15),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF344D38),
            ),
          ),
        ),
      ],
    );
  }
}
