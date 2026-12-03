
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/transaction_provider.dart';

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({super.key});

  @override
  State<ManageOrdersScreen> createState() => _ManageOrdersScreenState();
}

class _ManageOrdersScreenState extends State<ManageOrdersScreen> {
  final Set<int> _updatingOrders = {};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TransactionProvider>().loadTransactions();
      }
    });
  }

  String formatRupiah(dynamic value) {
    final amount = double.tryParse(value.toString()) ?? 0;

    return 'Rp ${amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  String statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Menunggu diproses';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: const Color(0xFF527A5B)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> updateStatus(int id, String status) async {
    if (_updatingOrders.contains(id)) return;

    setState(() => _updatingOrders.add(id));

    try {
      final provider = context.read<TransactionProvider>();

      final success = await provider.updateTransactionStatus(id, status);

      if (!mounted) return;

      if (success) {
        await provider.loadTransactions();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status pesanan #$id berhasil diperbarui.'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Gagal mengubah status.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _updatingOrders.remove(id));
      }
    }
  }

  Widget orderDetail(dynamic order) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi Pelanggan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 14),
          infoRow(
            Icons.person_outline,
            'Nama pelanggan',
            order.userName,
          ),
          infoRow(
            Icons.person_pin_outlined,
            'Nama penerima',
            order.recipientName,
          ),
          infoRow(
            Icons.phone_outlined,
            'Nomor HP',
            order.recipientPhone,
          ),
          infoRow(
            Icons.location_on_outlined,
            'Alamat pengiriman',
            order.shippingAddress,
          ),
          const Divider(height: 24),
          const Text(
            'Produk yang Dibeli',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),

          if (order.details.isEmpty)
            const Text(
              'Detail produk belum tersedia.',
              style: TextStyle(color: Colors.grey),
            )
          else
            ...order.details.map<Widget>((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${item.quantity} ${item.unit} × ${formatRupiah(item.price)}',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Subtotal: ${formatRupiah(item.subtotal)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF527A5B),
                      ),
                    ),
                  ],
                ),
              );
            }),

          const Divider(height: 24),
          infoRow(
            Icons.payment,
            'Metode pembayaran',
            order.paymentMethod,
          ),
          infoRow(
            Icons.receipt_long,
            'Total pembayaran',
            formatRupiah(order.totalAmount),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text(
          'Kelola Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF253D2B),
        elevation: 0,
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.errorMessage != null &&
              provider.transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(provider.errorMessage!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: provider.loadTransactions,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          if (provider.transactions.isEmpty) {
            return const Center(
              child: Text('Belum ada pesanan masuk.'),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadTransactions,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.transactions.length,
              itemBuilder: (context, index) {
                final order = provider.transactions[index];
                final isUpdating = _updatingOrders.contains(order.id);

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Pesanan #${order.id}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor(order.status)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                statusLabel(order.status),
                                style: TextStyle(
                                  color: statusColor(order.status),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text('Pelanggan: ${order.userName}'),
                        const SizedBox(height: 6),
                        Text(
                          'Total: ${formatRupiah(order.totalAmount)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Theme(
                          data: Theme.of(context).copyWith(
                            dividerColor: Colors.transparent,
                          ),
                          child: ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            title: const Text(
                              'Lihat Detail Pesanan',
                              style: TextStyle(
                                color: Color(0xFF527A5B),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            children: [
                              orderDetail(order),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: [
                            'pending',
                            'completed',
                            'cancelled',
                          ].contains(order.status)
                              ? order.status
                              : null,
                          decoration: const InputDecoration(
                            labelText: 'Ubah Status Pesanan',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'pending',
                              child: Text('Menunggu diproses'),
                            ),
                            DropdownMenuItem(
                              value: 'completed',
                              child: Text('Selesai'),
                            ),
                            DropdownMenuItem(
                              value: 'cancelled',
                              child: Text('Dibatalkan'),
                            ),
                          ],
                          onChanged: isUpdating
                              ? null
                              : (value) {
                                  if (value != null &&
                                      value != order.status) {
                                    updateStatus(order.id, value);
                                  }
                                },
                        ),
                        if (isUpdating) ...[
                          const SizedBox(height: 12),
                          const LinearProgressIndicator(),
                          const SizedBox(height: 6),
                          const Text('Menyimpan perubahan...'),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
