import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/cart_screen.dart';

enum CartRequestStatus { pending, accepted, rejected, expired }

class CartRequest {
  final String id;
  final String customerId;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String deliveryAddress;
  final String city;
  final String state;
  final String postalCode;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final CartRequestStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? riderId;
  final String? riderName;
  final String? notes;
  final String? rejectionReason;

  const CartRequest({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.deliveryAddress,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.riderId,
    this.riderName,
    this.notes,
    this.rejectionReason,
  });

  factory CartRequest.fromMap(Map<String, dynamic> data) {
    // Helper function to convert Firestore Timestamp to DateTime
    DateTime _parseDateTime(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is DateTime) return value;
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.parse(value);
      return DateTime.now();
    }

    return CartRequest(
      id: data['id'] as String,
      customerId: data['customerId'] as String,
      customerName: data['customerName'] as String,
      customerEmail: data['customerEmail'] as String,
      customerPhone: data['customerPhone'] as String? ?? '',
      deliveryAddress: data['deliveryAddress'] as String,
      city: data['city'] as String? ?? '',
      state: data['state'] as String? ?? '',
      postalCode: data['postalCode'] as String? ?? '',
      items:
          (data['items'] as List<dynamic>?)
              ?.map((item) => CartItem.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      subtotal: (data['subtotal'] as num).toDouble(),
      deliveryFee: (data['deliveryFee'] as num).toDouble(),
      total: (data['total'] as num).toDouble(),
      status: CartRequestStatus.values.firstWhere(
        (e) => e.toString() == 'CartRequestStatus.${data['status']}',
        orElse: () => CartRequestStatus.pending,
      ),
      createdAt: _parseDateTime(data['createdAt']),
      updatedAt: data['updatedAt'] != null
          ? _parseDateTime(data['updatedAt'])
          : null,
      riderId: data['riderId'] as String?,
      riderName: data['riderName'] as String?,
      notes: data['notes'] as String?,
      rejectionReason: data['rejectionReason'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
      'deliveryAddress': deliveryAddress,
      'city': city,
      'state': state,
      'postalCode': postalCode,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'total': total,
      'status': status.toString().split('.').last,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'riderId': riderId,
      'riderName': riderName,
      'notes': notes,
      'rejectionReason': rejectionReason,
    };
  }

  CartRequest copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? deliveryAddress,
    String? city,
    String? state,
    String? postalCode,
    List<CartItem>? items,
    double? subtotal,
    double? deliveryFee,
    double? total,
    CartRequestStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? riderId,
    String? riderName,
    String? notes,
    String? rejectionReason,
  }) {
    return CartRequest(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      total: total ?? this.total,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      riderId: riderId ?? this.riderId,
      riderName: riderName ?? this.riderName,
      notes: notes ?? this.notes,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  String get statusDisplayName {
    switch (status) {
      case CartRequestStatus.pending:
        return 'Pending';
      case CartRequestStatus.accepted:
        return 'Accepted';
      case CartRequestStatus.rejected:
        return 'Rejected';
      case CartRequestStatus.expired:
        return 'Expired';
    }
  }

  String get fullAddress {
    final parts = <String>[];
    if (deliveryAddress.isNotEmpty) parts.add(deliveryAddress);
    if (city.isNotEmpty) parts.add(city);
    if (state.isNotEmpty) parts.add(state);
    if (postalCode.isNotEmpty) parts.add(postalCode);
    return parts.join(', ');
  }
}
