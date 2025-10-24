import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/cart_service.dart';
import '../services/profile_service.dart';
import '../models/user_profile.dart';

class CartItem {
  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });
  final String id;
  final String name;
  final double price;
  int quantity;

  factory CartItem.fromMap(Map<String, dynamic> data) {
    return CartItem(
      id: data['id'] as String,
      name: data['name'] as String,
      price: (data['price'] as num).toDouble(),
      quantity: data['quantity'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'price': price, 'quantity': quantity};
  }

  double get total => price * quantity;
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    // Check if an item was passed from menu screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dynamic args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['action'] == 'add' && args['item'] is CartItem) {
        final cartService = Provider.of<CartService>(context, listen: false);
        cartService.addToCart(args['item'] as CartItem);
      }
    });
  }

  Future<void> _submitCartRequest(
    BuildContext context,
    CartService cartService,
  ) async {
    try {
      print('CartScreen: Starting cart request submission process');

      // Get profile service
      final profileService = Provider.of<ProfileService>(
        context,
        listen: false,
      );

      // Ensure profile is loaded
      if (profileService.currentProfile == null) {
        await profileService.loadProfile();
      }

      final profile = profileService.currentProfile;
      if (profile == null) {
        print('CartScreen: No profile found, showing profile creation dialog');
        _showProfileRequiredDialog(context);
        return;
      }

      // Check if profile has required information
      if (!profile.hasBasicInfo || !profile.hasAddressInfo) {
        print(
          'CartScreen: Profile incomplete, showing profile completion dialog',
        );
        _showProfileIncompleteDialog(context, profile);
        return;
      }

      print('CartScreen: Profile is complete, proceeding with cart request');
      print('CartScreen: Customer: ${profile.name}, Email: ${profile.email}');
      print('CartScreen: Address: ${profile.fullAddress}');

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Submitting your request...'),
            ],
          ),
        ),
      );

      // Submit cart request
      final requestId = await cartService.submitCartRequest(
        customerName: profile.name,
        customerEmail: profile.email,
        customerPhone: profile.phone ?? '',
        deliveryAddress: profile.address ?? '',
        city: profile.city ?? '',
        state: profile.state ?? '',
        postalCode: profile.postalCode ?? '',
      );

      // Close loading dialog
      Navigator.of(context).pop();

      if (requestId != null) {
        print(
          'CartScreen: Cart request submitted successfully with ID: $requestId',
        );

        // Clear cart
        cartService.clearCart();

        // Show success dialog
        showDialog<void>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('Request Submitted Successfully!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Request ID: #${requestId.substring(requestId.length - 6)}',
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your cart request has been submitted to available riders. You will be notified when a rider accepts or rejects your request.',
                ),
                const SizedBox(height: 8),
                Text('Total: OMR ${cartService.total.toStringAsFixed(2)}'),
                const SizedBox(height: 8),
                Text('Delivery Address: ${profile.fullAddress}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushReplacementNamed('/customer');
                },
                child: const Text('Continue Shopping'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/orders-profile');
                },
                child: const Text('View Requests'),
              ),
            ],
          ),
        );
      } else {
        print('CartScreen: Failed to submit cart request');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to submit request. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('CartScreen: Error submitting cart request: $e');
      // Close loading dialog if it's open
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // This method is kept for backward compatibility but not used in the new flow
  // Customers now submit cart requests instead of placing orders directly
  /*
  Future<void> _placeOrder(
    BuildContext context,
    CartService cartService,
  ) async {
    try {
      print('CartScreen: Starting order placement process');

      // Get profile service and order service
      final profileService = Provider.of<ProfileService>(
        context,
        listen: false,
      );
      final orderService = Provider.of<OrderService>(context, listen: false);

      // Ensure profile is loaded
      if (profileService.currentProfile == null) {
        await profileService.loadProfile();
      }

      final profile = profileService.currentProfile;
      if (profile == null) {
        print('CartScreen: No profile found, showing profile creation dialog');
        _showProfileRequiredDialog(context);
        return;
      }

      // Check if profile has required information
      if (!profile.hasBasicInfo || !profile.hasAddressInfo) {
        print(
          'CartScreen: Profile incomplete, showing profile completion dialog',
        );
        _showProfileIncompleteDialog(context, profile);
        return;
      }

      print('CartScreen: Profile is complete, proceeding with order');
      print('CartScreen: Customer: ${profile.name}, Email: ${profile.email}');
      print('CartScreen: Address: ${profile.fullAddress}');

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Placing your order...'),
            ],
          ),
        ),
      );

      // Create order
      final orderId = await orderService.createOrder(
        cartItems: cartService.cartItems,
        customerName: profile.name,
        customerEmail: profile.email,
        customerPhone: profile.phone ?? '',
        deliveryAddress: profile.address ?? '',
        city: profile.city ?? '',
        state: profile.state ?? '',
        postalCode: profile.postalCode ?? '',
        subtotal: cartService.cartSubtotal,
        deliveryFee: cartService.deliveryFee,
        total: cartService.total,
      );

      // Close loading dialog
      Navigator.of(context).pop();

      if (orderId != null) {
        print('CartScreen: Order created successfully with ID: $orderId');

        // Clear cart
        cartService.clearCart();

        // Show success dialog
        showDialog<void>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('Order Placed Successfully!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order ID: #$orderId'),
                const SizedBox(height: 8),
                const Text(
                  'Your order has been placed and will be prepared shortly.',
                ),
                const SizedBox(height: 8),
                Text('Total: OMR ${cartService.total.toStringAsFixed(2)}'),
                const SizedBox(height: 8),
                Text('Delivery Address: ${profile.fullAddress}'),
              ],
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushReplacementNamed(
                    '/order-confirmation',
                    arguments: orderId,
                  );
                },
                child: const Text('View Order'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushReplacementNamed('/home');
                },
                child: const Text('Back to Home'),
              ),
            ],
          ),
        );
      } else {
        print('CartScreen: Failed to create order');
        _showErrorDialog(context, 'Failed to place order. Please try again.');
      }
    } catch (e) {
      print('CartScreen: Error placing order: $e');
      // Close loading dialog if it's open
      Navigator.of(context).pop();
      _showErrorDialog(context, 'Error placing order: $e');
    }
  }
  */

  void _showProfileRequiredDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Profile Required'),
        content: const Text(
          'You need to create a profile before placing an order. This helps us deliver your food to the correct address.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamed('/profile-creation');
            },
            child: const Text('Create Profile'),
          ),
        ],
      ),
    );
  }

  void _showProfileIncompleteDialog(BuildContext context, UserProfile profile) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Complete Your Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your profile is missing required information for delivery:',
            ),
            const SizedBox(height: 8),
            if (profile.phone == null || profile.phone!.isEmpty)
              const Text('• Phone number'),
            if (profile.address == null || profile.address!.isEmpty)
              const Text('• Delivery address'),
            if (profile.city == null || profile.city!.isEmpty)
              const Text('• City'),
            const SizedBox(height: 8),
            const Text('Please complete your profile to place an order.'),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamed('/profile-creation');
            },
            child: const Text('Complete Profile'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartService>(
      builder: (context, cartService, child) {
        final cartItems = cartService.cartItems;
        final cartSubtotal = cartService.cartSubtotal;
        final deliveryFee = cartService.deliveryFee;
        final total = cartService.total;

        return Scaffold(
          appBar: AppBar(title: const Text('Your Cart')),
          body: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cartItems.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (BuildContext context, int index) {
              final CartItem item = cartItems[index];
              return Card(
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Text(
                    'OMR ${(item.price * item.quantity).toStringAsFixed(2)}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        onPressed: () => cartService.decreaseQty(item.id),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(item.quantity.toString()),
                      IconButton(
                        onPressed: () => cartService.increaseQty(item.id),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Text('Subtotal'),
                    Text('OMR ${cartSubtotal.toStringAsFixed(2)}'),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Text('Delivery fee'),
                    Text('OMR ${deliveryFee.toStringAsFixed(2)}'),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Text(
                      'Total',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'OMR ${total.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: cartItems.isEmpty
                      ? null
                      : () => _submitCartRequest(context, cartService),
                  child: const Text('Submit Request'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
