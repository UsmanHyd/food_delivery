import 'package:flutter/foundation.dart';
import '../screens/cart_screen.dart';
import 'cart_request_service.dart';

class CartService extends ChangeNotifier {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  final List<CartItem> _cart = <CartItem>[];

  List<CartItem> get cartItems => List<CartItem>.unmodifiable(_cart);

  int get itemCount =>
      _cart.fold(0, (int sum, CartItem item) => sum + item.quantity);

  double get cartSubtotal =>
      _cart.fold(0.0, (double sum, CartItem i) => sum + i.price * i.quantity);

  double get deliveryFee => _cart.isEmpty ? 0 : 2.5;

  double get total => cartSubtotal + deliveryFee;

  void addToCart(CartItem item) {
    final int index = _cart.indexWhere((CartItem i) => i.id == item.id);
    if (index >= 0) {
      _cart[index].quantity += 1;
    } else {
      _cart.add(item);
    }
    notifyListeners();
  }

  void increaseQty(String id) {
    final int index = _cart.indexWhere((CartItem i) => i.id == id);
    if (index >= 0) {
      _cart[index].quantity += 1;
      notifyListeners();
    }
  }

  void decreaseQty(String id) {
    final int index = _cart.indexWhere((CartItem i) => i.id == id);
    if (index >= 0) {
      if (_cart[index].quantity > 1) {
        _cart[index].quantity -= 1;
      } else {
        _cart.removeAt(index);
      }
      notifyListeners();
    }
  }

  void removeItem(String id) {
    _cart.removeWhere((CartItem item) => item.id == id);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  bool isItemInCart(String id) {
    return _cart.any((CartItem item) => item.id == id);
  }

  int getItemQuantity(String id) {
    final int index = _cart.indexWhere((CartItem i) => i.id == id);
    return index >= 0 ? _cart[index].quantity : 0;
  }

  // Submit cart as a request to riders
  Future<String?> submitCartRequest({
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String deliveryAddress,
    required String city,
    required String state,
    required String postalCode,
    String? notes,
  }) async {
    if (_cart.isEmpty) {
      return 'Cart is empty';
    }

    final cartRequestService = CartRequestService();
    return await cartRequestService.submitCartRequest(
      cartItems: _cart,
      customerName: customerName,
      customerEmail: customerEmail,
      customerPhone: customerPhone,
      deliveryAddress: deliveryAddress,
      city: city,
      state: state,
      postalCode: postalCode,
      subtotal: cartSubtotal,
      deliveryFee: deliveryFee,
      total: total,
      notes: notes,
    );
  }
}
