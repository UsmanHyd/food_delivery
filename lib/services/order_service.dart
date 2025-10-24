import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/order.dart' as order_model;
import '../screens/cart_screen.dart';

class OrderService extends ChangeNotifier {
  static final OrderService _instance = OrderService._internal();
  factory OrderService() => _instance;
  OrderService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<order_model.Order> _orders = [];
  bool _isLoading = false;
  String? _error;

  List<order_model.Order> get orders =>
      List<order_model.Order>.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Create a new order
  Future<String?> createOrder({
    required List<CartItem> cartItems,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String deliveryAddress,
    required String city,
    required String state,
    required String postalCode,
    required double subtotal,
    required double deliveryFee,
    required double total,
    String? notes,
  }) async {
    try {
      print('OrderService: Creating new order');

      final user = _auth.currentUser;
      if (user == null) {
        print('OrderService: No authenticated user');
        return null;
      }

      _isLoading = true;
      _error = null;
      notifyListeners();

      // Generate order ID
      final orderId = DateTime.now().millisecondsSinceEpoch.toString();

      // Convert cart items to order items
      final orderItems = cartItems
          .map(
            (cartItem) => order_model.OrderItem(
              id: cartItem.id,
              name: cartItem.name,
              price: cartItem.price,
              quantity: cartItem.quantity,
            ),
          )
          .toList();

      // Create order object
      final order = order_model.Order(
        id: orderId,
        customerId: user.uid,
        customerName: customerName,
        customerEmail: customerEmail,
        customerPhone: customerPhone,
        deliveryAddress: deliveryAddress,
        city: city,
        state: state,
        postalCode: postalCode,
        items: orderItems,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        total: total,
        status: order_model.OrderStatus.pending,
        createdAt: DateTime.now(),
        notes: notes,
      );

      print('OrderService: Saving order to Firestore');
      print('OrderService: Order data: ${order.toMap()}');

      // Save to Firestore
      await _db.collection('orders').doc(orderId).set(order.toMap());

      print('OrderService: Order saved successfully');

      // Add to local list
      _orders.insert(0, order);

      _isLoading = false;
      notifyListeners();

      return orderId;
    } catch (e) {
      print('OrderService: Error creating order: $e');
      _error = 'Failed to create order: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Load orders for current user
  Future<void> loadUserOrders() async {
    try {
      print('OrderService: Loading user orders');

      final user = _auth.currentUser;
      if (user == null) {
        print('OrderService: No authenticated user');
        _orders = [];
        notifyListeners();
        return;
      }

      _isLoading = true;
      _error = null;
      notifyListeners();

      print('OrderService: Loading orders for user: ${user.uid}');

      final querySnapshot = await _db
          .collection('orders')
          .where('customerId', isEqualTo: user.uid)
          .get();

      print('OrderService: Found ${querySnapshot.docs.length} orders');

      _orders =
          querySnapshot.docs
              .map((doc) => order_model.Order.fromMap(doc.data()))
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      print('OrderService: Orders loaded successfully');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('OrderService: Error loading orders: $e');
      _error = 'Failed to load orders: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load all orders (for riders)
  Future<void> loadAllOrders() async {
    try {
      print('OrderService: Loading all orders');

      _isLoading = true;
      _error = null;
      notifyListeners();

      final querySnapshot = await _db.collection('orders').get();

      print('OrderService: Found ${querySnapshot.docs.length} orders');

      _orders =
          querySnapshot.docs
              .map((doc) => order_model.Order.fromMap(doc.data()))
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      print('OrderService: All orders loaded successfully');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('OrderService: Error loading all orders: $e');
      _error = 'Failed to load orders: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update order status
  Future<bool> updateOrderStatus(
    String orderId,
    order_model.OrderStatus newStatus, {
    String? riderId,
    String? riderName,
  }) async {
    try {
      print('OrderService: Updating order status');
      print('OrderService: Order ID: $orderId, New Status: $newStatus');

      final updateData = {
        'status': newStatus.toString().split('.').last,
        'updatedAt': DateTime.now(),
      };

      if (riderId != null) {
        updateData['riderId'] = riderId;
      }
      if (riderName != null) {
        updateData['riderName'] = riderName;
      }

      await _db.collection('orders').doc(orderId).update(updateData);

      // Update local order
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index >= 0) {
        _orders[index] = _orders[index].copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
          riderId: riderId ?? _orders[index].riderId,
          riderName: riderName ?? _orders[index].riderName,
        );
        notifyListeners();
      }

      print('OrderService: Order status updated successfully');
      return true;
    } catch (e) {
      print('OrderService: Error updating order status: $e');
      _error = 'Failed to update order: $e';
      notifyListeners();
      return false;
    }
  }

  // Get order by ID
  order_model.Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  // Get orders by status
  List<order_model.Order> getOrdersByStatus(order_model.OrderStatus status) {
    return _orders.where((order) => order.status == status).toList();
  }

  // Clear orders (for sign out)
  void clearOrders() {
    print('OrderService: Clearing orders');
    _orders = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
