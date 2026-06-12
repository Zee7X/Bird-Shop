class OrderItem {
  final String productId;
  final String name;
  final double price;
  final int quantity;

  OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  factory OrderItem.fromMap(Map<String, dynamic> data) {
    return OrderItem(
      productId: data['productId'] ?? '',
      name: data['name'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      quantity: data['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String userName;
  final List<OrderItem> items;
  final double totalPrice;
  final String address;
  final String status; // 'pending', 'confirmed', 'shipped', 'rejected'
  final String? paymentProofUrl;
  final String? trackingNumber;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.items,
    required this.totalPrice,
    required this.address,
    required this.status,
    this.paymentProofUrl,
    this.trackingNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> data) {
    return OrderModel(
      id: data['id'] ?? '',
      userId: data['user_id'] ?? '',
      userName: data['user_name'] ?? '',
      items: (data['items'] as List<dynamic>)
          .map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
          .toList(),
      totalPrice: (data['total_price'] ?? 0).toDouble(),
      address: data['address'] ?? '',
      status: data['status'] ?? 'pending',
      paymentProofUrl: data['payment_proof_url'],
      trackingNumber: data['tracking_number'],
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'])
          : DateTime.now(),
      updatedAt: data['updated_at'] != null
          ? DateTime.parse(data['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
      'user_id': userId,
      'user_name': userName,
      'items': items.map((item) => item.toMap()).toList(),
      'total_price': totalPrice,
      'address': address,
      'status': status,
      'payment_proof_url': paymentProofUrl,
      'tracking_number': trackingNumber,
    };
  }
}
