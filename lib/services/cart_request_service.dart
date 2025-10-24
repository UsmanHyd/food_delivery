import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/cart_request.dart';
import '../screens/cart_screen.dart';

class CartRequestService extends ChangeNotifier {
  static final CartRequestService _instance = CartRequestService._internal();
  factory CartRequestService() {
    print('CartRequestService: Factory called - creating/getting instance');
    return _instance;
  }
  CartRequestService._internal() {
    print('CartRequestService: Constructor called - initializing service');
  }

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<CartRequest> _requests = [];
  bool _isLoading = false;
  String? _error;

  List<CartRequest> get requests => List<CartRequest>.unmodifiable(_requests);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Submit a cart request
  Future<String?> submitCartRequest({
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
      print('CartRequestService: Submitting cart request');

      final user = _auth.currentUser;
      if (user == null) {
        print('CartRequestService: No authenticated user');
        return null;
      }

      _isLoading = true;
      _error = null;
      notifyListeners();

      // Generate request ID
      final requestId = DateTime.now().millisecondsSinceEpoch.toString();

      // Convert cart items to request items
      final requestItems = cartItems
          .map(
            (cartItem) => CartItem(
              id: cartItem.id,
              name: cartItem.name,
              price: cartItem.price,
              quantity: cartItem.quantity,
            ),
          )
          .toList();

      // Create cart request object
      final cartRequest = CartRequest(
        id: requestId,
        customerId: user.uid,
        customerName: customerName,
        customerEmail: customerEmail,
        customerPhone: customerPhone,
        deliveryAddress: deliveryAddress,
        city: city,
        state: state,
        postalCode: postalCode,
        items: requestItems,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        total: total,
        status: CartRequestStatus.pending,
        createdAt: DateTime.now(),
        notes: notes,
      );

      print('CartRequestService: Saving cart request to Firestore');
      print('CartRequestService: Request data: ${cartRequest.toMap()}');

      // Save to Firestore
      await _db
          .collection('cart_requests')
          .doc(requestId)
          .set(cartRequest.toMap());

      print('CartRequestService: Cart request saved successfully');

      // Add to local list
      _requests.insert(0, cartRequest);

      _isLoading = false;
      notifyListeners();

      return requestId;
    } catch (e) {
      print('CartRequestService: Error submitting cart request: $e');
      _error = 'Failed to submit cart request: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Load all cart requests (for riders)
  Future<void> loadAllRequests() async {
    try {
      print('CartRequestService: Loading all cart requests - START');
      print('CartRequestService: Current user: ${_auth.currentUser?.uid}');

      _isLoading = true;
      _error = null;
      notifyListeners();

      // Add a small delay to ensure Firebase is ready
      await Future.delayed(const Duration(milliseconds: 200));

      final querySnapshot = await _db
          .collection('cart_requests')
          .orderBy('createdAt', descending: true)
          .get();

      print('CartRequestService: Found ${querySnapshot.docs.length} requests');

      _requests = querySnapshot.docs
          .map((doc) => CartRequest.fromMap(doc.data()))
          .toList();

      print('CartRequestService: All requests loaded successfully - END');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('CartRequestService: Error loading all requests: $e');
      _error = 'Failed to load requests: $e';
      _isLoading = false;
      notifyListeners();

      // Retry once after a delay
      await Future.delayed(const Duration(seconds: 2));
      if (_error != null) {
        print('CartRequestService: Retrying load all requests...');
        await loadAllRequests();
      }
    }
  }

  // Load cart requests for current user
  Future<void> loadUserRequests() async {
    try {
      print('CartRequestService: Loading user cart requests');

      final user = _auth.currentUser;
      if (user == null) {
        print('CartRequestService: No authenticated user');
        _requests = [];
        notifyListeners();
        return;
      }

      _isLoading = true;
      _error = null;
      notifyListeners();

      final querySnapshot = await _db
          .collection('cart_requests')
          .where('customerId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .get();

      print(
        'CartRequestService: Found ${querySnapshot.docs.length} user requests',
      );

      _requests = querySnapshot.docs
          .map((doc) => CartRequest.fromMap(doc.data()))
          .toList();

      print('CartRequestService: User requests loaded successfully');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('CartRequestService: Error loading user requests: $e');
      _error = 'Failed to load requests: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Accept a cart request
  Future<bool> acceptRequest(
    String requestId, {
    String? riderId,
    String? riderName,
  }) async {
    try {
      print('CartRequestService: Accepting cart request');
      print('CartRequestService: Request ID: $requestId');

      final updateData = {'status': 'accepted', 'updatedAt': DateTime.now()};

      if (riderId != null) {
        updateData['riderId'] = riderId;
      }
      if (riderName != null) {
        updateData['riderName'] = riderName;
      }

      await _db.collection('cart_requests').doc(requestId).update(updateData);

      // Update local request
      final index = _requests.indexWhere((request) => request.id == requestId);
      if (index >= 0) {
        _requests[index] = _requests[index].copyWith(
          status: CartRequestStatus.accepted,
          updatedAt: DateTime.now(),
          riderId: riderId ?? _requests[index].riderId,
          riderName: riderName ?? _requests[index].riderName,
        );
        notifyListeners();
      }

      print('CartRequestService: Cart request accepted successfully');
      return true;
    } catch (e) {
      print('CartRequestService: Error accepting cart request: $e');
      _error = 'Failed to accept request: $e';
      notifyListeners();
      return false;
    }
  }

  // Reject a cart request
  Future<bool> rejectRequest(
    String requestId, {
    String? rejectionReason,
    String? riderId,
    String? riderName,
  }) async {
    try {
      print('CartRequestService: Rejecting cart request');
      print('CartRequestService: Request ID: $requestId');

      final updateData = {'status': 'rejected', 'updatedAt': DateTime.now()};

      if (rejectionReason != null) {
        updateData['rejectionReason'] = rejectionReason;
      }
      if (riderId != null) {
        updateData['riderId'] = riderId;
      }
      if (riderName != null) {
        updateData['riderName'] = riderName;
      }

      await _db.collection('cart_requests').doc(requestId).update(updateData);

      // Update local request
      final index = _requests.indexWhere((request) => request.id == requestId);
      if (index >= 0) {
        _requests[index] = _requests[index].copyWith(
          status: CartRequestStatus.rejected,
          updatedAt: DateTime.now(),
          rejectionReason: rejectionReason ?? _requests[index].rejectionReason,
          riderId: riderId ?? _requests[index].riderId,
          riderName: riderName ?? _requests[index].riderName,
        );
        notifyListeners();
      }

      print('CartRequestService: Cart request rejected successfully');
      return true;
    } catch (e) {
      print('CartRequestService: Error rejecting cart request: $e');
      _error = 'Failed to reject request: $e';
      notifyListeners();
      return false;
    }
  }

  // Get request by ID
  CartRequest? getRequestById(String requestId) {
    try {
      return _requests.firstWhere((request) => request.id == requestId);
    } catch (e) {
      return null;
    }
  }

  // Get requests by status
  List<CartRequest> getRequestsByStatus(CartRequestStatus status) {
    return _requests.where((request) => request.status == status).toList();
  }

  // Clear requests (for sign out)
  void clearRequests() {
    print('CartRequestService: Clearing requests');
    _requests = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
