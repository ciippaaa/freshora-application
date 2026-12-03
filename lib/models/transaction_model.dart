
class TransactionItem {
  final int productId;
  final String productName;
  final String unit;
  final int quantity;
  final double price;
  final double subtotal;
  final String? productImage;

  TransactionItem({
    required this.productId,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.price,
    required this.subtotal,
    this.productImage,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    final rawQuantity = json['quantity'];

    final parsedQuantity = int.tryParse('$rawQuantity') ??
        (double.tryParse('$rawQuantity') ?? 0).toInt();

    return TransactionItem(
      productId: int.tryParse(
            '${json['product_id'] ?? json['productId'] ?? 0}',
          ) ??
          0,
      productName: (
        json['product_name'] ??
        json['productName'] ??
        'Produk'
      ).toString(),
      unit: (json['unit'] ?? '').toString(),
      quantity: parsedQuantity,
      price: double.tryParse('${json['price'] ?? 0}') ?? 0,
      subtotal: double.tryParse('${json['subtotal'] ?? 0}') ?? 0,
      productImage: json['product_image']?.toString() ??
          json['productImage']?.toString(),
    );
  }
}

class TransactionModel {
  final int id;
  final String userName;
  final String recipientName;
  final String recipientPhone;
  final String shippingAddress;
  final double totalAmount;
  final String paymentMethod;
  final String status;
  final DateTime? transactionDate;
  final List<TransactionItem> details;

  TransactionModel({
    required this.id,
    required this.userName,
    required this.recipientName,
    required this.recipientPhone,
    required this.shippingAddress,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    required this.transactionDate,
    required this.details,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    String readString(String snakeCase, String camelCase) {
      final value = json[snakeCase] ?? json[camelCase];

      if (value == null) return '';

      return value.toString().trim();
    }

    final rawDetails = json['details'];

    return TransactionModel(
      id: int.tryParse(
            '${json['id'] ?? json['transaction_id'] ?? 0}',
          ) ??
          0,
      userName: readString('user_name', 'userName'),
      recipientName: readString('recipient_name', 'recipientName'),
      recipientPhone: readString('recipient_phone', 'recipientPhone'),
      shippingAddress: readString('shipping_address', 'shippingAddress'),
      totalAmount:
          double.tryParse('${json['total_amount'] ?? 0}') ?? 0,
      paymentMethod: (
        json['payment_method'] ??
        json['paymentMethod'] ??
        '-'
      ).toString(),
      status: (json['status'] ?? 'pending').toString(),
      transactionDate: DateTime.tryParse(
        (json['transaction_date'] ??
                json['transactionDate'] ??
                '')
            .toString(),
      ),
      details: rawDetails is List
          ? rawDetails
              .whereType<Map>()
              .map(
                (item) => TransactionItem.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : [],
    );
  }
}
